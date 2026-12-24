import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the value matches a confirmation field.
///
/// By convention the confirmation field is `<attribute>_confirmation`.
/// A custom [confirmationField] can be provided.
///
/// Requires a [RuleContext]. Returns `false` when context is missing.
class Confirmed extends Rule {
  final String? confirmationField;

  /// Creates a [Confirmed] rule.
  const Confirmed({this.confirmationField, super.message});

  @override
  String get name => 'confirmed';

  @override
  String get message => 'The :attribute field confirmation does not match.';

  @override
  Map<String, Object?> get parameters => {
    if (confirmationField != null) 'other': confirmationField,
  };

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (context == null) return false;
    final other = confirmationField ?? '${context.attribute}_confirmation';
    return value == context.valueOf(other);
  }
}
