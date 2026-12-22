import 'package:test/test.dart';
import 'package:valtix/valtix.dart';

void main() {
  group('Date', () {
    const rule = Date();

    test('accepts DateTime', () {
      expect(rule.validate(DateTime(2026, 1, 1)), isTrue);
    });

    test('accepts parseable date strings', () {
      expect(rule.validate('2026-12-21'), isTrue);
      expect(rule.validate('2026-12-21T10:30:00Z'), isTrue);
    });

    test('rejects invalid date strings', () {
      expect(rule.validate('not-a-date'), isFalse);
      expect(rule.validate('2026-99-99'), isFalse);
    });

    test('returns true for null and false for other types', () {
      expect(rule.validate(null), isTrue);
      expect(rule.validate(123), isFalse);
    });
  });

  group('DateFormat', () {
    const rule = DateFormat('yyyy-MM-dd');

    test('accepts matching format', () {
      expect(rule.validate('2026-12-21'), isTrue);
    });

    test('rejects non-matching format', () {
      expect(rule.validate('21/12/2026'), isFalse);
      expect(rule.validate('2026-1-1'), isFalse);
    });

    test('rejects invalid calendar dates', () {
      expect(rule.validate('2024-02-30'), isFalse);
      expect(rule.validate('2023-02-29'), isFalse);
    });

    test('supports datetime formats', () {
      const dt = DateFormat('yyyy-MM-dd HH:mm:ss');
      expect(dt.validate('2026-12-21 13:45:30'), isTrue);
      expect(dt.validate('2026-12-21 99:45:30'), isFalse);
    });

    test('returns true for null and false for non-string', () {
      expect(rule.validate(null), isTrue);
      expect(rule.validate(DateTime.now()), isFalse);
    });
  });

  group('Uuid', () {
    const rule = Uuid();

    test('accepts valid uuids', () {
      expect(rule.validate('550e8400-e29b-41d4-a716-446655440000'), isTrue);
      expect(rule.validate('550E8400-E29B-41D4-A716-446655440000'), isTrue);
    });

    test('rejects invalid uuids', () {
      expect(rule.validate('not-a-uuid'), isFalse);
      expect(rule.validate('550e8400e29b41d4a716446655440000'), isFalse);
      expect(rule.validate('550e8400-e29b-41d4-a716-44665544000Z'), isFalse);
    });

    test('null/non-string behavior', () {
      expect(rule.validate(null), isTrue);
      expect(rule.validate(123), isFalse);
    });
  });

  group('Json', () {
    const rule = Json();

    test('accepts valid json', () {
      expect(rule.validate('{"a":1}'), isTrue);
      expect(rule.validate('[1,2,3]'), isTrue);
      expect(rule.validate('"hello"'), isTrue);
      expect(rule.validate('123'), isTrue);
      expect(rule.validate('null'), isTrue);
    });

    test('rejects invalid json', () {
      expect(rule.validate('{a:1}'), isFalse);
      expect(rule.validate('hello'), isFalse);
      expect(rule.validate(''), isFalse);
    });

    test('null/non-string behavior', () {
      expect(rule.validate(null), isTrue);
      expect(rule.validate({'a': 1}), isFalse);
    });
  });

  group('Ip', () {
    const rule = Ip();

    test('accepts valid IPv4', () {
      expect(rule.validate('127.0.0.1'), isTrue);
      expect(rule.validate('255.255.255.255'), isTrue);
      expect(rule.validate('0.0.0.0'), isTrue);
    });

    test('rejects invalid IPv4', () {
      expect(rule.validate('256.0.0.1'), isFalse);
      expect(rule.validate('1.2.3'), isFalse);
      expect(rule.validate('1.2.3.4.5'), isFalse);
    });

    test('accepts valid IPv6', () {
      expect(rule.validate('::1'), isTrue);
      expect(rule.validate('2001:0db8:85a3:0000:0000:8a2e:0370:7334'), isTrue);
      expect(rule.validate('2001:db8::8a2e:370:7334'), isTrue);
      expect(rule.validate('::'), isTrue);
    });

    test('rejects invalid IPv6', () {
      expect(rule.validate('gggg::1'), isFalse);
      expect(rule.validate('1:2:3:4:5:6:7'), isFalse);
      expect(rule.validate('1:2:3:4:5:6:7:8:9'), isFalse);
    });

    test('Ip.v4 restricts version', () {
      const v4 = Ip.v4();
      expect(v4.validate('127.0.0.1'), isTrue);
      expect(v4.validate('::1'), isFalse);
      expect(v4.name, 'ipv4');
    });

    test('Ip.v6 restricts version', () {
      const v6 = Ip.v6();
      expect(v6.validate('::1'), isTrue);
      expect(v6.validate('127.0.0.1'), isFalse);
      expect(v6.name, 'ipv6');
    });

    test('null/non-string behavior', () {
      expect(rule.validate(null), isTrue);
      expect(rule.validate(123), isFalse);
    });
  });
}
