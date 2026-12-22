import 'dart:async';

import 'package:test/test.dart';
import 'package:valtix/valtix.dart';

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

void main() {
  group('ValidationEngine', () {
    test('returns valid result when all rules pass', () async {
      final result = await Valtix.validateFields([
        const FieldValidation(
          name: 'name',
          value: 'Daniel',
          rules: [Min(3), Max(50)],
        ),
        const FieldValidation(
          name: 'email',
          value: 'daniel@example.com',
          rules: [Email()],
        ),
      ]);

      expect(result.isValid, isTrue);
      expect(result.isNotValid, isFalse);
      expect(result.errors, isEmpty);
      expect(result.firstError, isNull);
    });

    test('collects all errors by field', () async {
      final result = await Valtix.validateFields([
        const FieldValidation(
          name: 'name',
          value: 'Da',
          rules: [Min(3), Max(50)],
        ),
        const FieldValidation(name: 'email', value: 'bad', rules: [Email()]),
      ]);

      expect(result.isValid, isFalse);
      expect(result.hasError('name'), isTrue);
      expect(result.hasError('email'), isTrue);
      expect(result.hasError('other'), isFalse);
      expect(result.errorsFor('name'), ['The name field must be at least 3.']);
      expect(result.errorsFor('email'), [
        'The email field must be a valid email address.',
      ]);
      expect(result.firstError, 'The name field must be at least 3.');
    });

    test('keeps rule metadata in error details', () async {
      final result = await Valtix.validateFields([
        const FieldValidation(name: 'age', value: 10, rules: [Min(18)]),
      ]);

      final detail = result.errorDetailsFor('age').single;
      expect(detail.attribute, 'age');
      expect(detail.rule, 'min');
      expect(detail.value, 10);
      expect(detail.parameters['min'], 18);
      expect(result.allErrors.single.rule, 'min');
    });

    test('applies field-level custom messages', () async {
      final result = await Valtix.validateFields([
        const FieldValidation(
          name: 'name',
          value: 'Da',
          rules: [Min(3)],
          messages: {
            'min': 'El nombre debe tener como mínimo :min caracteres.',
          },
        ),
      ]);

      expect(
        result.errorsFor('name').single,
        'El nombre debe tener como mínimo 3 caracteres.',
      );
    });

    test('uses global/locale message configuration', () async {
      Valtix.resetMessages();
      Valtix.configure(
        messages: ValtixMessages.fromJson(const {
          'email': 'El campo :attribute no es un correo válido.',
        }, locale: 'es'),
      );

      final result = await Valtix.validateFields([
        const FieldValidation(name: 'correo', value: 'bad', rules: [Email()]),
      ]);

      expect(
        result.errorsFor('correo').single,
        'El campo correo no es un correo válido.',
      );
      Valtix.resetMessages();
    });

    test('cross-field rules work with data context', () async {
      final result = await Valtix.validateFields([
        const FieldValidation(
          name: 'password',
          value: 'secret',
          rules: [Confirmed()],
        ),
        const FieldValidation(
          name: 'password_confirmation',
          value: 'other',
          rules: [],
        ),
      ]);

      expect(result.hasError('password'), isTrue);
      expect(
        result.errorsFor('password').single,
        'The password field confirmation does not match.',
      );
    });

    test('same/different rules use other field values', () async {
      final same = await Valtix.validateFields([
        const FieldValidation(name: 'a', value: 1, rules: [Same('b')]),
        const FieldValidation(name: 'b', value: 1, rules: []),
      ]);
      final different = await Valtix.validateFields([
        const FieldValidation(name: 'a', value: 1, rules: [Different('b')]),
        const FieldValidation(name: 'b', value: 1, rules: []),
      ]);

      expect(same.isValid, isTrue);
      expect(different.isValid, isFalse);
    });

    test('nullable skips other rules when value is null', () async {
      final result = await Valtix.validateFields([
        const FieldValidation(
          name: 'age',
          value: null,
          rules: [Nullable(), Integer(), Min(18)],
        ),
      ]);

      expect(result.isValid, isTrue);
    });

    test('nullable does not skip when value is not null', () async {
      final result = await Valtix.validateFields([
        const FieldValidation(
          name: 'age',
          value: 10,
          rules: [Nullable(), Integer(), Min(18)],
        ),
      ]);

      expect(result.isValid, isFalse);
      expect(result.errorsFor('age'), ['The age field must be at least 18.']);
    });

    test('non-presence rules are skipped on null without nullable', () async {
      final result = await Valtix.validateFields([
        const FieldValidation(name: 'email', value: null, rules: [Email()]),
      ]);

      expect(result.isValid, isTrue);
    });

    test('required still fails on null', () async {
      final result = await Valtix.validateFields([
        const FieldValidation(
          name: 'email',
          value: null,
          rules: [Required(), Email()],
        ),
      ]);

      expect(result.isValid, isFalse);
      expect(result.errorsFor('email'), ['The email field is required.']);
    });

    test('present uses isPresent metadata', () async {
      final missing = await Valtix.validateFields([
        const FieldValidation(
          name: 'name',
          value: null,
          rules: [Present()],
          isPresent: false,
        ),
      ]);
      final present = await Valtix.validateFields([
        const FieldValidation(
          name: 'name',
          value: null,
          rules: [Present()],
          isPresent: true,
        ),
      ]);

      expect(missing.isValid, isFalse);
      expect(present.isValid, isTrue);
    });

    test('validateSync works for sync rules', () {
      final result = Valtix.validateFieldsSync([
        const FieldValidation(name: 'name', value: 'Ok', rules: [Min(2)]),
      ]);

      expect(result.isValid, isTrue);
    });

    test('validateSync throws for async rules', () {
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

    test('async validation supports async rules', () async {
      final result = await Valtix.validateFields([
        const FieldValidation(
          name: 'email',
          value: 'taken@example.com',
          rules: [
            AsyncUniqueEmail({'taken@example.com'}),
          ],
        ),
      ]);

      expect(result.isValid, isFalse);
      expect(result.errorDetailsFor('email').single.rule, 'unique_email');
    });

    test('does not mutate input field list or values', () async {
      final rules = <Rule>[const Min(3)];
      final fields = <FieldValidation>[
        FieldValidation(name: 'name', value: 'Daniel', rules: rules),
      ];

      final result = await Valtix.validateFields(fields);

      expect(result.isValid, isTrue);
      expect(fields.single.value, 'Daniel');
      expect(fields.single.rules, same(rules));
      expect(rules, hasLength(1));
    });
  });
}
