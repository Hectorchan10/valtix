import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// When the field is present, it must not be empty.
///
/// If the field is not present in the context data, this rule passes.
/// If present, the value follows the same "empty" definition as [Required].
class Filled extends Rule {
  /// Creates a [Filled] rule.
  const Filled({super.message});

  @override
  String get name => 'filled';

  @override
  String get message => 'The :attribute field must not be empty when present.';

  @override
  bool get validatesNull => true;

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (context != null && !context.hasField(context.attribute)) {
      return true;
    }
    if (value == null) return false;
    if (value is String) return value.trim().isNotEmpty;
    if (value is Iterable) return value.isNotEmpty;
    if (value is Map) return value.isNotEmpty;
    return true;
  }
}
