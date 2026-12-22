import 'dart:async';

import 'package:test/test.dart';
import 'package:valtix/valtix.dart';

part 'validation_options_test.valtix.dart';

class StrongPassword extends Rule {
  const StrongPassword();

  @override
  String get name => 'strong_password';

  @override
  String get message =>
      'La contraseña debe contener mayúsculas, minúsculas y números.';

  @override
  bool validate(Object? value, {RuleContext? context}) {
    if (value is! String) return false;
    return RegExp(r'[A-Z]').hasMatch(value) &&
        RegExp(r'[a-z]').hasMatch(value) &&
        RegExp(r'[0-9]').hasMatch(value);
  }
}

class AsyncUniqueEmail extends Rule {
  final Set<String> taken;
  const AsyncUniqueEmail(this.taken);

  @override
  String get name => 'unique_email';

  @override
  String get message => 'The :attribute has already been taken.';

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) async {
    await Future<void>.delayed(const Duration(milliseconds: 1));
    if (value is! String) return false;
    return !taken.contains(value.toLowerCase());
  }
}

@Valtix()
class RegisterData {
  @Validate([Min(3), Max(50)])
  final String name;

  @Validate([Email()])
  final String email;

  @Validate([Min(8), StrongPassword()])
  final String password;

  const RegisterData({
    required this.name,
    required this.email,
    required this.password,
  });
}

@Valtix()
class ProfileData {
  @Validate([Required(), Min(2)])
  final String? username;

  @Validate([Email()])
  final String? email;

  @Validate([Same('email')])
  final String? emailConfirmation;

  const ProfileData({this.username, this.email, this.emailConfirmation});
}

void main() {
  group('ValidationOptions / API', () {
    test('modelo válido con extensión', () async {
      Valtix.resetMessages();
      final result = await const RegisterData(
        name: 'Daniel',
        email: 'daniel@example.com',
        password: 'Secret123',
      ).validate();

      expect(result.isValid, isTrue);
      expect(result.hasErrors, isFalse);
      expect(result.errors, isEmpty);
      expect(result.errorCount, 0);
      expect(result.firstError, isNull);
    });

    test('modelo inválido con varios errores por campo', () async {
      Valtix.resetMessages();
      final result = await const RegisterData(
        name: 'Da',
        email: 'bad',
        password: 'weak',
      ).validate();

      expect(result.isNotValid, isTrue);
      expect(result.hasError('name'), isTrue);
      expect(result.hasError('email'), isTrue);
      expect(result.hasError('password'), isTrue);
      // password fails Min(8) and StrongPassword
      expect(result.errorDetailsFor('password').length, 2);
      expect(result.errorDetailsFor('password').map((e) => e.rule).toList(), [
        'min',
        'strong_password',
      ]);
    });

    test('errores en varios campos', () async {
      final result = await const RegisterData(
        name: '',
        email: 'x',
        password: '',
      ).validate();

      expect(result.errors.keys, containsAll(['name', 'email', 'password']));
      expect(result.errorCount, greaterThanOrEqualTo(3));
    });

    test('reglas personalizadas', () async {
      final result = await const RegisterData(
        name: 'Daniel',
        email: 'daniel@example.com',
        password: 'weakpassword',
      ).validate();

      expect(result.isValid, isFalse);
      expect(result.hasError('password'), isTrue);
      expect(
        result.firstErrorFor('password'),
        'La contraseña debe contener mayúsculas, minúsculas y números.',
      );
      expect(result.errorDetailsFor('password').single.rule, 'strong_password');
    });

    test('reglas que consultan otros campos', () async {
      final ok = await const ProfileData(
        username: 'dan',
        email: 'a@b.com',
        emailConfirmation: 'a@b.com',
      ).validate();
      final bad = await const ProfileData(
        username: 'dan',
        email: 'a@b.com',
        emailConfirmation: 'other@b.com',
      ).validate();

      expect(ok.isValid, isTrue);
      expect(bad.hasError('emailConfirmation'), isTrue);
      expect(bad.errorDetailsFor('emailConfirmation').single.rule, 'same');
    });

    test('idiomas diferentes en validaciones simultáneas', () async {
      Valtix.resetMessages();
      Valtix.configure(locale: 'en');

      final esFuture = const RegisterData(
        name: 'Da',
        email: 'bad',
        password: 'weak',
      ).validate(options: const ValidationOptions(locale: 'es'));

      final enFuture = const RegisterData(
        name: 'Da',
        email: 'bad',
        password: 'weak',
      ).validate(options: const ValidationOptions(locale: 'en'));

      final results = await Future.wait([esFuture, enFuture]);
      final es = results[0];
      final en = results[1];

      expect(
        es.errorsFor('email').single,
        'El campo email debe ser un correo electrónico válido.',
      );
      expect(
        en.errorsFor('email').single,
        'The email field must be a valid email address.',
      );
      // global config unchanged
      expect(Valtix.localeName, 'en');
    });

    test('mensajes personalizados por campo se mantienen', () async {
      // Uses field-level custom message from annotations_test.dart model style.
      final result = await Valtix.validateFields([
        const FieldValidation(
          name: 'password',
          value: 'short',
          rules: [Min(8)],
          messages: {
            'min': 'La contraseña debe tener al menos :min caracteres.',
          },
        ),
      ]);

      expect(
        result.errorsFor('password'),
        contains('La contraseña debe tener al menos 8 caracteres.'),
      );
    });

    test('validación de campos específicos con only', () async {
      final result = await const RegisterData(
        name: 'Da', // invalid
        email: 'bad', // invalid
        password: 'Secret123', // valid
      ).validate(options: const ValidationOptions(only: ['email']));

      expect(result.hasError('name'), isFalse);
      expect(result.hasError('email'), isTrue);
      expect(result.hasError('password'), isFalse);
      expect(result.errorCount, 1);
    });

    test('exclusión de campos con except', () async {
      final result = await const RegisterData(
        name: 'Da', // invalid
        email: 'bad', // invalid
        password: 'Secret123', // valid
      ).validate(options: const ValidationOptions(except: ['name', 'email']));

      expect(result.isValid, isTrue);
    });

    test('only y except combinados: only delimita, except excluye', () async {
      final result =
          await const RegisterData(
            name: 'Da',
            email: 'bad',
            password: 'weak',
          ).validate(
            options: const ValidationOptions(
              only: ['name', 'email'],
              except: ['email'],
            ),
          );

      expect(result.hasError('name'), isTrue);
      expect(result.hasError('email'), isFalse);
      expect(result.hasError('password'), isFalse);
    });

    test('detención en el primer error', () async {
      final result = await const RegisterData(
        name: 'Da',
        email: 'bad',
        password: 'weak',
      ).validate(options: const ValidationOptions(stopOnFirstError: true));

      expect(result.isValid, isFalse);
      expect(result.errorCount, 1);
      expect(result.allErrors.single.attribute, 'name');
    });

    test('stopOnFirstError se detiene dentro del campo', () async {
      final result = await Valtix.validateFields([
        const FieldValidation(
          name: 'password',
          value: 'weak',
          rules: [Min(8), StrongPassword()],
        ),
      ], options: const ValidationOptions(stopOnFirstError: true));

      expect(result.errorCount, 1);
      expect(result.firstErrorDetail?.rule, 'min');
    });

    test('valores nulos con regla required', () async {
      final result = await const ProfileData().validate();
      expect(result.hasError('username'), isTrue);
      expect(result.errorDetailsFor('username').first.rule, 'required');
      // email/emailConfirmation have no Required and are nullable by absence
      expect(result.hasError('email'), isFalse);
    });

    test('tipos incompatibles retornan false (sin lanzar)', () async {
      final result = await Valtix.validateFields([
        const FieldValidation(name: 'age', value: 'abc', rules: [Min(18)]),
        const FieldValidation(name: 'name', value: 123, rules: [Email()]),
      ]);

      expect(result.isValid, isFalse);
      expect(result.errorDetailsFor('age').single.rule, 'min');
      expect(result.errorDetailsFor('name').single.rule, 'email');
    });

    test('reglas sync y async funcionan', () async {
      final syncResult = Valtix.validateFieldsSync([
        const FieldValidation(name: 'name', value: 'Ok', rules: [Min(2)]),
      ]);
      expect(syncResult.isValid, isTrue);

      final asyncResult = await Valtix.validateFields([
        const FieldValidation(
          name: 'email',
          value: 'taken@example.com',
          rules: [
            AsyncUniqueEmail({'taken@example.com'}),
          ],
        ),
      ]);
      expect(asyncResult.isValid, isFalse);
      expect(asyncResult.errorDetailsFor('email').single.rule, 'unique_email');

      expect(
        () => Valtix.validateFieldsSync([
          const FieldValidation(
            name: 'email',
            value: 'a@b.com',
            rules: [
              AsyncUniqueEmail({'taken@example.com'}),
            ],
          ),
        ]),
        throwsA(isA<StateError>()),
      );
    });

    test(
      'extensión generada delega al motor central (validate/validateSync)',
      () async {
        const model = RegisterData(
          name: 'Daniel',
          email: 'daniel@example.com',
          password: 'Secret123',
        );

        final asyncResult = await model.validate();
        final syncResult = model.validateSync();

        expect(asyncResult.isValid, isTrue);
        expect(syncResult.isValid, isTrue);
        expect(model.$valtixFields.length, 3);
      },
    );

    test('configure acepta options por defecto', () async {
      Valtix.resetMessages();
      Valtix.configure(
        locale: 'es',
        options: const ValidationOptions(stopOnFirstError: true),
      );

      final result = await const RegisterData(
        name: 'Da',
        email: 'bad',
        password: 'weak',
      ).validate();

      expect(result.errorCount, 1);
      Valtix.resetMessages();
    });

    test('per-call options prevalecen sobre default global', () async {
      Valtix.resetMessages();
      Valtix.configure(
        locale: 'es',
        options: const ValidationOptions(stopOnFirstError: true),
      );

      // Per-call options override defaults entirely.
      final result = await const RegisterData(
        name: 'Da',
        email: 'bad',
        password: 'weak',
      ).validate(options: const ValidationOptions(stopOnFirstError: false));

      expect(result.errorCount, greaterThan(1));
      Valtix.resetMessages();
    });

    test('locale por llamada no muta configuración global', () async {
      Valtix.resetMessages();
      Valtix.configure(locale: 'en');

      await const RegisterData(
        name: 'Da',
        email: 'bad',
        password: 'weak',
      ).validate(options: const ValidationOptions(locale: 'es'));

      final after = await const RegisterData(
        name: 'Da',
        email: 'bad',
        password: 'weak',
      ).validate();

      expect(
        after.errorsFor('email').single,
        'The email field must be a valid email address.',
      );
      expect(Valtix.localeName, 'en');
      Valtix.resetMessages();
    });
  });
}
