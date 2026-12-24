import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the value is a lowercase string.
///
/// Returns `true` for `null`, `false` for non-string values.
class Lowercase extends Rule {
  /// Creates a [Lowercase] rule.
  const Lowercase({super.message});

  @override
  String get name => 'lowercase';

  @override
  String get message => 'The :attribute field must be lowercase.';

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is! String) return false;
    return value == value.toLowerCase();
  }
}
