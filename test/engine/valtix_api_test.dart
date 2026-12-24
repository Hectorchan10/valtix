import 'package:test/test.dart';
import 'package:valtix/valtix.dart';

class _Model {
  final String name;
  const _Model(this.name);
}

class _ModelAdapter extends ValtixAdapter<_Model> {
  const _ModelAdapter();
  @override
  List<FieldValidation> fieldsOf(_Model model) {
    return [
      FieldValidation(
        name: 'name',
        value: model.name,
        rules: const [Required()],
      ),
    ];
  }
}

void main() {
  group('Valtix API', () {
    tearDown(() {
      Valtix.reset();
    });

    test('resetRegistry clears custom rules', () {
      Valtix.register(const _DummyRule());
      expect(Valtix.registry.contains('dummy'), isTrue);
      Valtix.resetRegistry();
      expect(Valtix.registry.contains('dummy'), isFalse);
    });

    test('reset clears config, adapters and registry', () async {
      Valtix.configure(
        locale: 'es',
        options: const ValidationOptions(stopOnFirstError: true),
      );
      Valtix.register(const _DummyRule());
      Valtix.registerAdapter(const _ModelAdapter());

      Valtix.reset();

      expect(Valtix.localeName, 'en');
      expect(Valtix.defaultOptions.stopOnFirstError, isFalse);
      expect(Valtix.registry.contains('dummy'), isFalse);
      expect(Valtix.adapterFor<_Model>(), isNull);
    });

    test('validate uses registered adapter for generic path', () async {
      Valtix.registerAdapter(const _ModelAdapter());
      final result = await Valtix.validate(const _Model('ok'));
      expect(result.isValid, isTrue);

      final invalid = await Valtix.validate(const _Model(''));
      expect(invalid.hasError('name'), isTrue);
    });

    test('validate throws helpful error when no adapter/schema exists', () {
      expect(
        () => Valtix.validateSync(const _Model('x')),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('Use the generated extension'),
          ),
        ),
      );
    });

    test('ValidationOptions.toString is readable', () {
      const options = ValidationOptions(
        stopOnFirstError: true,
        only: ['a'],
      );
      expect(options.toString(), contains('stopOnFirstError: true'));
      expect(options.toString(), contains('only: [a]'));
    });
  });
}

class _DummyRule extends Rule {
  const _DummyRule();
  @override
  String get name => 'dummy';
  @override
  String get message => 'dummy';
  @override
  bool validate(Object? value, {RuleContext? context}) => true;
}
