import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Fails unless the value represents an affirmative acceptance.
///
/// Accepted values: `true`, `1`, `'1'`, `'true'`, `'yes'`, `'on'`
/// (string comparisons are case-insensitive).
class Accepted extends Rule {
  /// Creates a [Accepted] rule.
  const Accepted({super.message});

  static const Set<String> _acceptedStrings = {'1', 'true', 'yes', 'on'};

  @override
  String get name => 'accepted';

  @override
  String get message => 'The :attribute field must be accepted.';

  @override
  bool get validatesNull => true;

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return false;
    if (value is bool) return value == true;
    if (value is num) return value == 1;
    if (value is String) return _acceptedStrings.contains(value.toLowerCase());
    return false;
  }
}
