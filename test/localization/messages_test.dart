import 'package:test/test.dart';
import 'package:valtix/valtix.dart';

void main() {
  group('ValtixMessages', () {
    test('creates from JSON map', () {
      final messages = ValtixMessages.fromJson({
        'required': 'El campo :attribute es obligatorio.',
        'min': 'Min :min',
        'ignored': 123,
      }, locale: 'es');

      expect(messages.locale, 'es');
      expect(messages['required'], 'El campo :attribute es obligatorio.');
      expect(messages['min'], 'Min :min');
      expect(messages.has('ignored'), isFalse);
    });

    test('merge overrides values', () {
      const base = ValtixMessages({'required': 'req', 'email': 'email'});
      const other = ValtixMessages({'required': 'nuevo'});
      final merged = base.merge(other);

      expect(merged['required'], 'nuevo');
      expect(merged['email'], 'email');
    });
  });

  group('MessageResolver', () {
    test('uses rule default message as fallback', () {
      const resolver = MessageResolver();
      const rule = Required();
      final message = resolver.resolve(attribute: 'name', rule: rule);

      expect(message, 'The name field is required.');
    });

    test('uses locale translation over default', () {
      final resolver = MessageResolver(
        localeMessages: ValtixMessages.fromJson(const {
          'required': 'El campo :attribute es obligatorio.',
        }, locale: 'es'),
      );

      final message = resolver.resolve(
        attribute: 'nombre',
        rule: const Required(),
      );
      expect(message, 'El campo nombre es obligatorio.');
    });

    test('uses global custom message over locale', () {
      final resolver = MessageResolver(
        localeMessages: ValtixMessages.fromJson(const {
          'required': 'Locale required',
        }),
        globalMessages: const {'required': 'Global :attribute required'},
      );

      final message = resolver.resolve(
        attribute: 'email',
        rule: const Required(),
      );
      expect(message, 'Global email required');
    });

    test('uses field-level custom message over global', () {
      const resolver = MessageResolver(globalMessages: {'min': 'Global min'});

      final message = resolver.resolve(
        attribute: 'name',
        rule: const Min(3),
        fieldMessages: const {
          'min': 'El nombre debe tener como mínimo :min caracteres.',
        },
      );

      expect(message, 'El nombre debe tener como mínimo 3 caracteres.');
    });

    test('interpolates rule parameters', () {
      const resolver = MessageResolver();
      final message = resolver.resolve(
        attribute: 'age',
        rule: const Between(18, 100),
      );

      expect(message, 'The age field must be between 18 and 100.');
    });

    test('interpolates :value and :other', () {
      const resolver = MessageResolver();
      final sameMessage = resolver.resolve(
        attribute: 'password_confirmation',
        rule: const Same('password'),
        value: 'abc',
      );
      expect(
        sameMessage,
        'The password_confirmation field must match password.',
      );

      final valueMessage = resolver.resolve(
        attribute: 'name',
        rule: const Min(3),
        value: 'ab',
        fieldMessages: const {'min': ':attribute (:value) is too short'},
      );
      expect(valueMessage, 'name (ab) is too short');
    });

    test('leaves unknown placeholders intact', () {
      const resolver = MessageResolver();
      final message = resolver.resolve(
        attribute: 'name',
        rule: const Required(),
        fieldMessages: const {'required': ':attribute missing :unknown'},
      );
      expect(message, 'name missing :unknown');
    });

    test('interpolates null value as "null"', () {
      const resolver = MessageResolver();
      final message = resolver.resolve(
        attribute: 'name',
        rule: const Required(),
        value: null,
        fieldMessages: const {'required': 'value=:value'},
      );
      expect(message, 'value=null');
    });

    test('extraParameters can provide custom placeholders', () {
      const resolver = MessageResolver();
      final message = resolver.resolve(
        attribute: 'start_date',
        rule: const Required(),
        fieldMessages: const {'required': ':attribute must be after :date'},
        extraParameters: const {'date': '2026-01-01'},
      );
      expect(message, 'start_date must be after 2026-01-01');
    });

    test('static interpolate works directly', () {
      final result = MessageResolver.interpolate('Hola :name, tienes :count', {
        'name': 'Daniel',
        'count': 3,
      });
      expect(result, 'Hola Daniel, tienes 3');
    });
  });

  group('Valtix global configuration', () {
    tearDown(() {
      Valtix.resetMessages();
      Valtix.registry.clear();
    });

    test('configure sets locale and global messages', () {
      Valtix.configure(
        messages: ValtixMessages.fromJson(const {
          'email': 'Correo inválido para :attribute',
        }, locale: 'es'),
        globalMessages: const {'required': 'Campo requerido'},
      );

      expect(Valtix.messages.locale, 'es');
      expect(Valtix.globalMessages['required'], 'Campo requerido');

      final resolver = Valtix.createMessageResolver();
      expect(
        resolver.resolve(attribute: 'correo', rule: const Email()),
        'Correo inválido para correo',
      );
      expect(
        resolver.resolve(attribute: 'nombre', rule: const Required()),
        'Campo requerido',
      );
    });

    test('createMessageResolver allows overrides', () {
      Valtix.configure(
        messages: ValtixMessages.fromJson(const {'required': 'global-locale'}),
      );

      final resolver = Valtix.createMessageResolver(
        localeMessages: ValtixMessages.fromJson(const {'required': 'override'}),
      );
      expect(
        resolver.resolve(attribute: 'x', rule: const Required()),
        'override',
      );
    });

    test('resetMessages restores default en configuration', () {
      Valtix.configure(
        locale: 'es',
        messages: ValtixMessages.fromJson(const {'required': 'x'}),
        globalMessages: const {'required': 'y'},
      );
      Valtix.resetMessages();
      expect(Valtix.localeName, 'en');
      expect(Valtix.messages.locale, 'en');
      expect(Valtix.globalMessages, isEmpty);
    });
  });
}
