import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the value is different from the value of another [field].
///
/// Requires a [RuleContext]. Returns `false` when context is missing.
class Different extends Rule {
  final String field;

  /// Creates a [Different] rule.
  const Different(this.field, {super.message});

  @override
  String get name => 'different';

  @override
  String get message => 'The :attribute field must be different from :other.';

  @override
  Map<String, Object?> get parameters => {'other': field};

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (context == null) return false;
    return value != context.valueOf(field);
  }
}
