import 'package:test/test.dart';
import 'package:valtix/valtix.dart';

void main() {
  group('Min', () {
    test('validates string length by runes', () {
      const rule = Min(3);
      expect(rule.validate('abc'), isTrue);
      expect(rule.validate('ab'), isFalse);
      expect(rule.validate('abcd'), isTrue);
    });

    test('validates numeric value', () {
      const rule = Min(18);
      expect(rule.validate(18), isTrue);
      expect(rule.validate(19), isTrue);
      expect(rule.validate(17), isFalse);
      expect(rule.validate(17.9), isFalse);
    });

    test('validates list length', () {
      const rule = Min(2);
      expect(rule.validate([1, 2]), isTrue);
      expect(rule.validate([1]), isFalse);
    });

    test('validates map length', () {
      const rule = Min(2);
      expect(rule.validate({'a': 1, 'b': 2}), isTrue);
      expect(rule.validate({'a': 1}), isFalse);
    });

    test('returns true for null', () {
      expect(const Min(3).validate(null), isTrue);
    });

    test('returns false for unsupported type', () {
      expect(const Min(3).validate(true), isFalse);
      expect(const Min(3).validate(Object()), isFalse);
    });

    test('exposes parameters and name', () {
      const rule = Min(5);
      expect(rule.name, 'min');
      expect(rule.parameters, {'min': 5});
    });
  });

  group('Max', () {
    test('validates string length', () {
      const rule = Max(5);
      expect(rule.validate('hello'), isTrue);
      expect(rule.validate('helloo'), isFalse);
    });

    test('validates numeric value', () {
      const rule = Max(100);
      expect(rule.validate(100), isTrue);
      expect(rule.validate(99), isTrue);
      expect(rule.validate(101), isFalse);
    });

    test('validates list length', () {
      const rule = Max(2);
      expect(rule.validate([1, 2]), isTrue);
      expect(rule.validate([1, 2, 3]), isFalse);
    });

    test('validates map length', () {
      const rule = Max(1);
      expect(rule.validate({'a': 1}), isTrue);
      expect(rule.validate({'a': 1, 'b': 2}), isFalse);
    });

    test('returns true for null', () {
      expect(const Max(3).validate(null), isTrue);
    });

    test('returns false for unsupported type', () {
      expect(const Max(3).validate(true), isFalse);
    });

    test('exposes parameters and name', () {
      const rule = Max(10);
      expect(rule.name, 'max');
      expect(rule.parameters, {'max': 10});
    });
  });

  group('Between', () {
    test('validates string length range', () {
      const rule = Between(3, 5);
      expect(rule.validate('abc'), isTrue);
      expect(rule.validate('abcde'), isTrue);
      expect(rule.validate('ab'), isFalse);
      expect(rule.validate('abcdef'), isFalse);
    });

    test('validates numeric range', () {
      const rule = Between(18, 100);
      expect(rule.validate(18), isTrue);
      expect(rule.validate(100), isTrue);
      expect(rule.validate(17), isFalse);
      expect(rule.validate(101), isFalse);
    });

    test('validates list length range', () {
      const rule = Between(1, 2);
      expect(rule.validate([1]), isTrue);
      expect(rule.validate([1, 2]), isTrue);
      expect(rule.validate([]), isFalse);
      expect(rule.validate([1, 2, 3]), isFalse);
    });

    test('validates map length range', () {
      const rule = Between(1, 2);
      expect(rule.validate({'a': 1}), isTrue);
      expect(rule.validate({'a': 1, 'b': 2, 'c': 3}), isFalse);
    });

    test('returns true for null', () {
      expect(const Between(1, 2).validate(null), isTrue);
    });

    test('returns false for unsupported type', () {
      expect(const Between(1, 2).validate(true), isFalse);
    });

    test('exposes parameters and name', () {
      const rule = Between(1, 10);
      expect(rule.name, 'between');
      expect(rule.parameters, {'min': 1, 'max': 10});
    });
  });
}
