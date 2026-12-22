import 'package:test/test.dart';
import 'package:valtix/valtix.dart';

void main() {
  group('Required', () {
    const rule = Required();

    test('fails on null', () {
      expect(rule.validate(null), isFalse);
    });

    test('fails on empty string', () {
      expect(rule.validate(''), isFalse);
      expect(rule.validate('   '), isFalse);
    });

    test('fails on empty list', () {
      expect(rule.validate([]), isFalse);
    });

    test('fails on empty map', () {
      expect(rule.validate({}), isFalse);
    });

    test('passes on non-empty string', () {
      expect(rule.validate('hello'), isTrue);
    });

    test('passes on non-empty list', () {
      expect(rule.validate([1]), isTrue);
    });

    test('passes on non-empty map', () {
      expect(rule.validate({'a': 1}), isTrue);
    });

    test('passes on numbers including zero', () {
      expect(rule.validate(0), isTrue);
      expect(rule.validate(0.0), isTrue);
      expect(rule.validate(-1), isTrue);
    });

    test('passes on false boolean', () {
      expect(rule.validate(false), isTrue);
    });

    test('has expected metadata', () {
      expect(rule.name, 'required');
      expect(rule.validatesNull, isTrue);
    });
  });

  group('Present', () {
    const rule = Present();

    test('passes when field exists in context', () {
      const ctx = RuleContext(attribute: 'name', data: {'name': null});
      expect(rule.validate(null, context: ctx), isTrue);
    });

    test('fails when field is missing in context', () {
      const ctx = RuleContext(attribute: 'name', data: {'other': 1});
      expect(rule.validate(null, context: ctx), isFalse);
    });

    test('fails when context is missing', () {
      expect(rule.validate('anything'), isFalse);
    });

    test('has expected metadata', () {
      expect(rule.name, 'present');
      expect(rule.validatesNull, isTrue);
    });
  });

  group('Nullable', () {
    const rule = Nullable();

    test('passes for null', () {
      expect(rule.validate(null), isTrue);
    });

    test('passes for any value', () {
      expect(rule.validate(''), isTrue);
      expect(rule.validate(0), isTrue);
      expect(rule.validate([]), isTrue);
    });

    test('has expected metadata', () {
      expect(rule.name, 'nullable');
      expect(rule.validatesNull, isTrue);
    });
  });

  group('Filled', () {
    const rule = Filled();

    test('fails on null when present', () {
      const ctx = RuleContext(attribute: 'name', data: {'name': null});
      expect(rule.validate(null, context: ctx), isFalse);
    });

    test('fails on empty string when present', () {
      const ctx = RuleContext(attribute: 'name', data: {'name': ''});
      expect(rule.validate('', context: ctx), isFalse);
    });

    test('passes when field is not present', () {
      const ctx = RuleContext(attribute: 'name', data: {});
      expect(rule.validate(null, context: ctx), isTrue);
    });

    test('passes on non-empty value when present', () {
      const ctx = RuleContext(attribute: 'name', data: {'name': 'Ana'});
      expect(rule.validate('Ana', context: ctx), isTrue);
    });

    test('has expected metadata', () {
      expect(rule.name, 'filled');
      expect(rule.validatesNull, isTrue);
    });
  });

  group('Accepted', () {
    const rule = Accepted();

    test('accepts true', () {
      expect(rule.validate(true), isTrue);
    });

    test('accepts 1 and "1"', () {
      expect(rule.validate(1), isTrue);
      expect(rule.validate('1'), isTrue);
    });

    test('accepts yes/on/true strings case-insensitively', () {
      expect(rule.validate('yes'), isTrue);
      expect(rule.validate('YES'), isTrue);
      expect(rule.validate('on'), isTrue);
      expect(rule.validate('true'), isTrue);
      expect(rule.validate('True'), isTrue);
    });

    test('rejects false', () {
      expect(rule.validate(false), isFalse);
    });

    test('rejects 0 and "0"', () {
      expect(rule.validate(0), isFalse);
      expect(rule.validate('0'), isFalse);
    });

    test('rejects null', () {
      expect(rule.validate(null), isFalse);
    });

    test('rejects random strings', () {
      expect(rule.validate('no'), isFalse);
      expect(rule.validate('maybe'), isFalse);
    });

    test('has expected metadata', () {
      expect(rule.name, 'accepted');
      expect(rule.validatesNull, isTrue);
    });
  });
}
