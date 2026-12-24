import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the value contains only alphabetic characters (A-Z, a-z).
///
/// Returns `true` for `null`, `false` for non-string or empty strings.
class Alpha extends Rule {
  /// Creates a [Alpha] rule.
  const Alpha({super.message});

  static final RegExp _pattern = RegExp(r'^[a-zA-Z]+$');

  @override
  String get name => 'alpha';

  @override
  String get message => 'The :attribute field must contain only letters.';

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is! String) return false;
    return _pattern.hasMatch(value);
  }
}
