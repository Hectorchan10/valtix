import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the value is an integer.
///
/// Accepts [int] values and [num] values with no fractional part.
/// Does not accept numeric strings. Returns `true` for `null`.
class Integer extends Rule {
  /// Creates a [Integer] rule.
  const Integer({super.message});

  @override
  String get name => 'integer';

  @override
  String get message => 'The :attribute field must be an integer.';

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is int) return true;
    if (value is num) return value.isFinite && value % 1 == 0;
    return false;
  }
}
