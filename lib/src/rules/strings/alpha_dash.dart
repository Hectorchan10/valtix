import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the value contains only letters, numbers, dashes, and
/// underscores (A-Z, a-z, 0-9, -, _).
///
/// Returns `true` for `null`, `false` for non-string values.
class AlphaDash extends Rule {
  /// Creates a [AlphaDash] rule.
  const AlphaDash({super.message});

  static final RegExp _pattern = RegExp(r'^[a-zA-Z0-9_-]+$');

  @override
  String get name => 'alpha_dash';

  @override
  String get message =>
      'The :attribute field must contain only letters, numbers, dashes, and underscores.';

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is! String) return false;
    return _pattern.hasMatch(value);
  }
}
