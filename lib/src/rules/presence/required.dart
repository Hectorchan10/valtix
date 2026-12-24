import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Fails when the value is null or empty.
///
/// "Empty" means:
/// - `null`
/// - an empty or whitespace-only [String]
/// - an empty [Iterable]
/// - an empty [Map]
class Required extends Rule {
  /// Creates a [Required] rule.
  const Required({super.message});

  @override
  String get name => 'required';

  @override
  String get message => 'The :attribute field is required.';

  @override
  bool get validatesNull => true;

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return false;
    if (value is String) return value.trim().isNotEmpty;
    if (value is Iterable) return value.isNotEmpty;
    if (value is Map) return value.isNotEmpty;
    return true;
  }
}
