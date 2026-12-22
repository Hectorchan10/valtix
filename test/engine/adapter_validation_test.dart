import 'package:test/test.dart';
import 'package:valtix/valtix.dart';

class RegisterData {
  final String name;
  final String email;
  final String password;
  final String? nickname;

  const RegisterData({
    required this.name,
    required this.email,
    required this.password,
    this.nickname,
  });
}

class RegisterDataValtixAdapter extends ValtixAdapter<RegisterData> {
  const RegisterDataValtixAdapter();

  @override
  List<FieldValidation> fieldsOf(RegisterData model) {
    return <FieldValidation>[
      FieldValidation(
        name: 'name',
        value: model.name,
        rules: const [Min(3), Max(50)],
        isRequired: true,
      ),
      FieldValidation(
        name: 'email',
        value: model.email,
        rules: const [Email()],
        isRequired: true,
      ),
      FieldValidation(
        name: 'password',
        value: model.password,
        rules: const [Min(8)],
        isRequired: true,
      ),
      FieldValidation(
        name: 'nickname',
        value: model.nickname,
        rules: const [Min(2)],
        isRequired: false,
      ),
    ];
  }
}

const adapter = RegisterDataValtixAdapter();

void main() {
  group('Valtix.validate with adapter', () {
    tearDown(Valtix.resetAdapters);

    test('validates valid model', () async {
      final result = await Valtix.validate(
        const RegisterData(
          name: 'Daniel',
          email: 'daniel@example.com',
          password: '12345678',
        ),
        adapter: adapter,
      );
      expect(result.isValid, isTrue);
    });

    test('returns errors for invalid model', () async {
      final result = await Valtix.validate(
        const RegisterData(name: 'Da', email: 'bad', password: '123'),
        adapter: adapter,
      );
      expect(result.isValid, isFalse);
      expect(result.errorsFor('name'), isNotEmpty);
    });

    test('registry lookup works', () async {
      Valtix.registerAdapter<RegisterData>(adapter);
      final result = await Valtix.validate(
        const RegisterData(
          name: 'Daniel',
          email: 'daniel@example.com',
          password: '12345678',
        ),
      );
      expect(result.isValid, isTrue);
    });
  });
}
