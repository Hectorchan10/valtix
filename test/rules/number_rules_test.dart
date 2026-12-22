import 'package:test/test.dart';
import 'package:valtix/valtix.dart';

void main() {
  group('Integer', () {
    const rule = Integer();

    test('accepts ints and whole nums', () {
      expect(rule.validate(10), isTrue);
      expect(rule.validate(-3), isTrue);
      expect(rule.validate(10.0), isTrue);
    });

    test('rejects decimals', () {
      expect(rule.validate(10.5), isFalse);
    });

    test('rejects numeric strings', () {
      expect(rule.validate('10'), isFalse);
    });

    test('returns true for null', () {
      expect(rule.validate(null), isTrue);
    });
  });

  group('Numeric', () {
    const rule = Numeric();

    test('accepts nums', () {
      expect(rule.validate(10), isTrue);
      expect(rule.validate(10.5), isTrue);
      expect(rule.validate(-0.5), isTrue);
    });

    test('accepts numeric strings', () {
      expect(rule.validate('10'), isTrue);
      expect(rule.validate('10.5'), isTrue);
      expect(rule.validate('  -3  '), isTrue);
    });

    test('rejects non-numeric strings', () {
      expect(rule.validate('abc'), isFalse);
      expect(rule.validate('10a'), isFalse);
    });

    test('returns true for null', () {
      expect(rule.validate(null), isTrue);
    });
  });

  group('MultipleOf', () {
    test('validates multiples', () {
      const rule = MultipleOf(5);
      expect(rule.validate(10), isTrue);
      expect(rule.validate(0), isTrue);
      expect(rule.validate(11), isFalse);
    });

    test('works with decimal factor', () {
      const rule = MultipleOf(0.5);
      expect(rule.validate(1.5), isTrue);
      expect(rule.validate(1.2), isFalse);
    });

    test('accepts numeric strings', () {
      const rule = MultipleOf(2);
      expect(rule.validate('4'), isTrue);
      expect(rule.validate('5'), isFalse);
    });

    test('returns false for factor 0', () {
      expect(const MultipleOf(0).validate(10), isFalse);
    });

    test('returns true for null and false for non-numeric', () {
      expect(const MultipleOf(2).validate(null), isTrue);
      expect(const MultipleOf(2).validate('abc'), isFalse);
    });
  });
}
