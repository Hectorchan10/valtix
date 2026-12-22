import 'package:test/test.dart';
import 'package:valtix/valtix.dart';

void main() {
  group('Same', () {
    const rule = Same('password');

    test('passes when values match', () {
      const ctx = RuleContext(
        attribute: 'password_confirmation',
        data: {'password': 'secret', 'password_confirmation': 'secret'},
      );
      expect(rule.validate('secret', context: ctx), isTrue);
    });

    test('fails when values differ', () {
      const ctx = RuleContext(
        attribute: 'password_confirmation',
        data: {'password': 'secret', 'password_confirmation': 'other'},
      );
      expect(rule.validate('other', context: ctx), isFalse);
    });

    test('fails without context', () {
      expect(rule.validate('secret'), isFalse);
    });

    test('exposes parameters', () {
      expect(rule.parameters, {'other': 'password'});
    });
  });

  group('Different', () {
    const rule = Different('username');

    test('passes when values differ', () {
      const ctx = RuleContext(
        attribute: 'password',
        data: {'username': 'daniel', 'password': 'secret'},
      );
      expect(rule.validate('secret', context: ctx), isTrue);
    });

    test('fails when values are equal', () {
      const ctx = RuleContext(
        attribute: 'password',
        data: {'username': 'same', 'password': 'same'},
      );
      expect(rule.validate('same', context: ctx), isFalse);
    });

    test('fails without context', () {
      expect(rule.validate('x'), isFalse);
    });
  });

  group('Confirmed', () {
    const rule = Confirmed();

    test('passes when confirmation matches', () {
      const ctx = RuleContext(
        attribute: 'password',
        data: {'password': 'secret', 'password_confirmation': 'secret'},
      );
      expect(rule.validate('secret', context: ctx), isTrue);
    });

    test('fails when confirmation differs', () {
      const ctx = RuleContext(
        attribute: 'password',
        data: {'password': 'secret', 'password_confirmation': 'nope'},
      );
      expect(rule.validate('secret', context: ctx), isFalse);
    });

    test('supports custom confirmation field', () {
      const custom = Confirmed(confirmationField: 'password_check');
      const ctx = RuleContext(
        attribute: 'password',
        data: {'password': 'secret', 'password_check': 'secret'},
      );
      expect(custom.validate('secret', context: ctx), isTrue);
    });

    test('fails without context', () {
      expect(rule.validate('secret'), isFalse);
    });
  });

  group('In', () {
    const rule = In(['admin', 'user']);

    test('passes when value is in list', () {
      expect(rule.validate('admin'), isTrue);
      expect(rule.validate('user'), isTrue);
    });

    test('fails when value is not in list', () {
      expect(rule.validate('guest'), isFalse);
    });

    test('returns true for null', () {
      expect(rule.validate(null), isTrue);
    });

    test('exposes parameters', () {
      expect(rule.parameters['allowed'], ['admin', 'user']);
    });
  });

  group('NotIn', () {
    const rule = NotIn(['banned', 'blocked']);

    test('passes when value is not in list', () {
      expect(rule.validate('active'), isTrue);
    });

    test('fails when value is in list', () {
      expect(rule.validate('banned'), isFalse);
    });

    test('returns true for null', () {
      expect(rule.validate(null), isTrue);
    });
  });
}
