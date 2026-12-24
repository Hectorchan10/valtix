import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the value is an uppercase string.
///
/// Returns `true` for `null`, `false` for non-string values.
class Uppercase extends Rule {
  /// Creates a [Uppercase] rule.
  const Uppercase({super.message});

  @override
  String get name => 'uppercase';

  @override
  String get message => 'The :attribute field must be uppercase.';

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is! String) return false;
    return value == value.toUpperCase();
  }
}
