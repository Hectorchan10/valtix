import 'dart:async';
import 'dart:convert';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the value is a valid JSON string.
///
/// Uses [jsonDecode] for verification. Returns `true` for `null`.
/// Returns `false` for non-string values or invalid JSON.
class Json extends Rule {
  /// Creates a [Json] rule.
  const Json({super.message});

  @override
  String get name => 'json';

  @override
  String get message => 'The :attribute field must be a valid JSON string.';

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is! String) return false;
    try {
      jsonDecode(value);
      return true;
    } catch (_) {
      return false;
    }
  }
}
