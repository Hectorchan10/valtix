import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the value is a well-formed email address.
///
/// Uses a pragmatic regular expression suitable for common email formats.
/// Returns `true` for `null`, `false` for non-string values.
class Email extends Rule {
  /// Creates a [Email] rule.
  const Email({super.message});

  static final RegExp _pattern = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$",
  );

  @override
  String get name => 'email';

  @override
  String get message => 'The :attribute field must be a valid email address.';

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is! String) return false;
    return _pattern.hasMatch(value);
  }
}
