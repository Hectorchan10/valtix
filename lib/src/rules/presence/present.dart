import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Fails when the field is not present in the input data.
///
/// This rule requires a [RuleContext] with the data map. If no context is
/// available, it returns `false` because presence cannot be confirmed.
class Present extends Rule {
  /// Creates a [Present] rule.
  const Present({super.message});

  @override
  String get name => 'present';

  @override
  String get message => 'The :attribute field must be present.';

  @override
  bool get validatesNull => true;

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (context == null) return false;
    return context.hasField(context.attribute);
  }
}
