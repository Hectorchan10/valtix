import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the value is a valid UUID string.
///
/// Accepts canonical 8-4-4-4-12 hexadecimal format, case-insensitive.
/// Returns `true` for `null`, `false` for non-string values.
class Uuid extends Rule {
  /// Creates a [Uuid] rule.
  const Uuid({super.message});

  static final RegExp _pattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  @override
  String get name => 'uuid';

  @override
  String get message => 'The :attribute field must be a valid UUID.';

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is! String) return false;
    return _pattern.hasMatch(value);
  }
}
