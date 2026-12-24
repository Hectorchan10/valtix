import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the value is equal to the value of another [field].
///
/// Requires a [RuleContext]. Returns `false` when context is missing.
class Same extends Rule {
  final String field;

  /// Creates a [Same] rule.
  const Same(this.field, {super.message});

  @override
  String get name => 'same';

  @override
  String get message => 'The :attribute field must match :other.';

  @override
  Map<String, Object?> get parameters => {'other': field};

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (context == null) return false;
    return value == context.valueOf(field);
  }
}
