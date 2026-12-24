import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the value contains only letters and numbers (A-Z, a-z, 0-9).
///
/// Returns `true` for `null`, `false` for non-string values.
class AlphaNum extends Rule {
  /// Creates a [AlphaNum] rule.
  const AlphaNum({super.message});

  static final RegExp _pattern = RegExp(r'^[a-zA-Z0-9]+$');

  @override
  String get name => 'alpha_num';

  @override
  String get message =>
      'The :attribute field must contain only letters and numbers.';

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is! String) return false;
    return _pattern.hasMatch(value);
  }
}
