import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Marks a field as nullable.
///
/// By itself this rule always passes. The validation engine treats a nullable
/// field whose value is `null` as valid and skips subsequent rules.
class Nullable extends Rule {
  /// Creates a [Nullable] rule.
  const Nullable({super.message});

  @override
  String get name => 'nullable';

  @override
  String get message => 'The :attribute field may be null.';

  @override
  bool get validatesNull => true;

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) => true;
}
