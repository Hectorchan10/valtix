import 'package:test/test.dart';
import 'package:valtix/valtix.dart';

part 'annotations_test.valtix.dart';

@Valtix()
class RegisterData {
  @Validate([Min(3), Max(50)])
  final String name;

  @Validate([Email()])
  final String email;

  @Validate([
    Min(8, message: 'La contraseña debe tener al menos :min caracteres.'),
  ])
  final String password;

  const RegisterData({
    required this.name,
    required this.email,
    required this.password,
  });
}

void main() {
  group('Annotations', () {
    test('Valtix annotation can be created as const', () {
      const annotation = Valtix();
      expect(annotation.locale, isNull);

      const withLocale = Valtix(locale: 'es');
      expect(withLocale.locale, 'es');
    });

    test('Validate annotation stores rules and label', () {
      const annotation = Validate([Min(3), Max(10)], label: 'Nombre');

      expect(annotation.rules, hasLength(2));
      expect(annotation.rules.first, isA<Min>());
      expect(annotation.label, 'Nombre');
    });

    test('annotations can be applied to model declarations', () {
      const model = RegisterData(
        name: 'Daniel',
        email: 'daniel@example.com',
        password: '12345678',
      );
      expect(model.name, 'Daniel');
    });
  });

  group('Automatic required detection contract', () {
    test('FieldValidation.isRequired adds Required when missing', () async {
      final result = await Valtix.validateFields([
        const FieldValidation(
          name: 'name',
          value: null,
          rules: [Min(3)],
          isRequired: true,
        ),
      ]);

      expect(result.isValid, isFalse);
      expect(result.errorDetailsFor('name').single.rule, 'required');
    });

    test('FieldValidation.isRequired does not duplicate Required', () {
      const field = FieldValidation(
        name: 'name',
        value: 'Daniel',
        rules: [Required(), Min(3)],
        isRequired: true,
      );

      final rules = field.effectiveRules();
      expect(rules.where((r) => r.name == 'required').length, 1);
    });

    test('label is used as :attribute in messages', () async {
      final result = await Valtix.validateFields([
        const FieldValidation(
          name: 'name',
          value: '',
          rules: [Required()],
          label: 'Nombre',
        ),
      ]);

      expect(result.errorsFor('name').single, 'The Nombre field is required.');
    });
  });
}
