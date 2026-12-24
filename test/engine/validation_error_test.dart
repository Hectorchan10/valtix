import 'package:test/test.dart';
import 'package:valtix/valtix.dart';

void main() {
  group('ValidationError', () {
    test('supports value equality', () {
      const a = ValidationError(
        attribute: 'email',
        rule: 'email',
        message: 'Invalid',
        value: 'x',
        parameters: {'a': 1},
      );
      const b = ValidationError(
        attribute: 'email',
        rule: 'email',
        message: 'Invalid',
        value: 'x',
        parameters: {'a': 1},
      );
      const c = ValidationError(
        attribute: 'email',
        rule: 'required',
        message: 'Invalid',
        value: 'x',
        parameters: {'a': 1},
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a == c, isFalse);
    });
  });
}
