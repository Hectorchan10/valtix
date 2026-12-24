import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the value is not contained in [disallowed].
///
/// Uses `==` equality. Returns `true` for `null`.
class NotIn extends Rule {
  final List<Object?> disallowed;

  /// Creates a [NotIn] rule.
  const NotIn(this.disallowed, {super.message});

  @override
  String get name => 'not_in';

  @override
  String get message => 'The selected :attribute is invalid.';

  @override
  Map<String, Object?> get parameters => {'disallowed': disallowed};

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    return !disallowed.contains(value);
  }
}
