import 'dart:async';

import 'package:test/test.dart';
import 'package:valtix/valtix.dart';

class StrongPassword extends Rule {
  const StrongPassword();

  @override
  String get name => 'strong_password';

  @override
  String get message =>
      'The :attribute must contain uppercase, lowercase, and numbers.';

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value is! String) return false;

    return value.contains(RegExp(r'[A-Z]')) &&
        value.contains(RegExp(r'[a-z]')) &&
        value.contains(RegExp(r'[0-9]'));
  }
}

class MinAgeRule extends Rule {
  final int minAge;
  const MinAgeRule(this.minAge);

  @override
  String get name => 'min_age';

  @override
  String get message => 'The :attribute must be at least :min_age years.';

  @override
  Map<String, Object?> get parameters => {'min_age': minAge};

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value is! int) return false;
    return value >= minAge;
  }
}

void main() {
  group('Custom rules', () {
    test('custom rule validates correctly', () {
      const rule = StrongPassword();
      expect(rule.validate('Abcdef1'), isTrue);
      expect(rule.validate('abcdef1'), isFalse);
      expect(rule.validate('ABCDEF1'), isFalse);
      expect(rule.validate('Abcdefg'), isFalse);
      expect(rule.validate(null), isFalse);
    });

    test('custom rule can expose parameters', () {
      const rule = MinAgeRule(18);
      expect(rule.validate(18), isTrue);
      expect(rule.validate(17), isFalse);
      expect(rule.parameters, {'min_age': 18});
    });
  });

  group('RuleRegistry', () {
    test('registers and resolves by name', () {
      final registry = RuleRegistry();
      const rule = StrongPassword();
      registry.register(rule);

      expect(registry.contains('strong_password'), isTrue);
      expect(registry.resolve('strong_password'), same(rule));
    });

    test('registerAll registers multiple rules', () {
      final registry = RuleRegistry();
      registry.registerAll(const [StrongPassword(), MinAgeRule(18)]);
      expect(registry.contains('strong_password'), isTrue);
      expect(registry.contains('min_age'), isTrue);
    });

    test('unregister and clear work', () {
      final registry = RuleRegistry();
      registry.register(const StrongPassword());
      registry.unregister('strong_password');
      expect(registry.contains('strong_password'), isFalse);

      registry.register(const StrongPassword());
      registry.clear();
      expect(registry.rules, isEmpty);
    });

    test('Valtix.register uses global registry', () {
      Valtix.registry.clear();
      Valtix.register(const StrongPassword());
      expect(Valtix.registry.resolve('strong_password'), isA<StrongPassword>());
      Valtix.registry.clear();
    });
  });

  group('RuleContext', () {
    test('exposes attribute and data', () {
      const ctx = RuleContext(attribute: 'email', data: {'email': 'a@b.com'});
      expect(ctx.attribute, 'email');
      expect(ctx.valueOf('email'), 'a@b.com');
      expect(ctx.hasField('email'), isTrue);
      expect(ctx.hasField('missing'), isFalse);
    });
  });
}
