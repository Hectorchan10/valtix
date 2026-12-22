import 'package:test/test.dart';
import 'package:valtix/valtix.dart';

void main() {
  group('Email', () {
    const rule = Email();

    test('accepts valid emails', () {
      expect(rule.validate('user@example.com'), isTrue);
      expect(rule.validate('user.name+tag@sub.domain.co'), isTrue);
    });

    test('rejects invalid emails', () {
      expect(rule.validate('not-an-email'), isFalse);
      expect(rule.validate('a@b'), isFalse);
      expect(rule.validate('@example.com'), isFalse);
      expect(rule.validate('user@.com'), isFalse);
    });

    test('returns true for null and false for non-string', () {
      expect(rule.validate(null), isTrue);
      expect(rule.validate(123), isFalse);
    });
  });

  group('Url', () {
    const rule = Url();

    test('accepts valid http/https urls', () {
      expect(rule.validate('https://example.com'), isTrue);
      expect(rule.validate('http://example.com/path?q=1'), isTrue);
    });

    test('rejects invalid urls', () {
      expect(rule.validate('not a url'), isFalse);
      expect(rule.validate('ftp://example.com'), isFalse);
      expect(rule.validate('https://'), isFalse);
    });

    test('returns true for null and false for non-string', () {
      expect(rule.validate(null), isTrue);
      expect(rule.validate(123), isFalse);
    });
  });

  group('Alpha', () {
    const rule = Alpha();

    test('accepts letters only', () {
      expect(rule.validate('abcXYZ'), isTrue);
    });

    test('rejects digits/symbols/empty', () {
      expect(rule.validate('abc123'), isFalse);
      expect(rule.validate('abc-'), isFalse);
      expect(rule.validate(''), isFalse);
    });

    test('null/non-string behavior', () {
      expect(rule.validate(null), isTrue);
      expect(rule.validate(123), isFalse);
    });
  });

  group('AlphaNum', () {
    const rule = AlphaNum();

    test('accepts letters and numbers', () {
      expect(rule.validate('abc123'), isTrue);
      expect(rule.validate('ABC'), isTrue);
    });

    test('rejects symbols and empty', () {
      expect(rule.validate('abc-123'), isFalse);
      expect(rule.validate(''), isFalse);
    });
  });

  group('AlphaDash', () {
    const rule = AlphaDash();

    test('accepts letters numbers dash underscore', () {
      expect(rule.validate('abc-123_DEF'), isTrue);
    });

    test('rejects spaces and symbols', () {
      expect(rule.validate('abc 123'), isFalse);
      expect(rule.validate('abc!'), isFalse);
    });
  });

  group('Lowercase', () {
    const rule = Lowercase();

    test('accepts lowercase', () {
      expect(rule.validate('hello world 123'), isTrue);
    });

    test('rejects uppercase', () {
      expect(rule.validate('Hello'), isFalse);
    });

    test('null/non-string behavior', () {
      expect(rule.validate(null), isTrue);
      expect(rule.validate(123), isFalse);
    });
  });

  group('Uppercase', () {
    const rule = Uppercase();

    test('accepts uppercase', () {
      expect(rule.validate('HELLO WORLD 123'), isTrue);
    });

    test('rejects lowercase', () {
      expect(rule.validate('Hello'), isFalse);
    });
  });

  group('StartsWith', () {
    const rule = StartsWith('GT');

    test('validates prefix', () {
      expect(rule.validate('GT-123'), isTrue);
      expect(rule.validate('XX-123'), isFalse);
    });

    test('exposes parameters', () {
      expect(rule.parameters, {'prefix': 'GT'});
    });
  });

  group('EndsWith', () {
    const rule = EndsWith('.com');

    test('validates suffix', () {
      expect(rule.validate('example.com'), isTrue);
      expect(rule.validate('example.org'), isFalse);
    });
  });

  group('Contains', () {
    const rule = Contains('dart');

    test('validates substring', () {
      expect(rule.validate('I love dart'), isTrue);
      expect(rule.validate('I love rust'), isFalse);
    });
  });

  group('Regex', () {
    const rule = Regex(r'^\d{3}-\d{2}$');

    test('validates pattern', () {
      expect(rule.validate('123-45'), isTrue);
      expect(rule.validate('12345'), isFalse);
    });

    test('returns true for null and false for non-string', () {
      expect(rule.validate(null), isTrue);
      expect(rule.validate(123), isFalse);
    });

    test('exposes parameters', () {
      expect(rule.parameters['pattern'], r'^\d{3}-\d{2}$');
    });
  });
}
