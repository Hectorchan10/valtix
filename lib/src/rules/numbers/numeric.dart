import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the value is numeric.
///
/// Accepts [num] values and strings that can be parsed with [num.tryParse].
/// Returns `true` for `null`.
class Numeric extends Rule {
  /// Creates a [Numeric] rule.
  const Numeric({super.message});

  @override
  String get name => 'numeric';

  @override
  String get message => 'The :attribute field must be numeric.';

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is num) return value.isFinite;
    if (value is String) return num.tryParse(value.trim()) != null;
    return false;
  }
}
