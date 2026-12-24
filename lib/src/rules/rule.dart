import 'dart:async';

import 'rule_context.dart';

/// Base class for all Valtix validation rules.
///
/// A rule is a small, reusable validator with:
/// - a stable [name] used in messages and error lookup
/// - a default [message] (can be overridden by translations/custom messages)
/// - optional [parameters] exposed to message interpolation
/// - a [validate] method containing the rule logic
///
/// Rules should be predictable:
/// - They must not throw for unsupported value types; return `false` instead.
/// - They must not mutate the input value or the context.
/// - Unless otherwise documented, rules that receive `null` return `true`
///   (they do not act as required). Presence rules are the exception.
abstract class Rule {
  /// Optional custom message provided at rule instantiation.
  final String? customMessage;

  /// Creates a rule with an optional custom [message].
  const Rule({String? message}) : customMessage = message;

  /// Stable identifier for this rule (e.g. `required`, `min`, `email`).
  String get name;

  /// Default human-readable error message.
  ///
  /// May contain placeholders like `:attribute`, `:min`, `:max`, `:other`.
  String get message;

  /// Parameters exposed for message interpolation.
  Map<String, Object?> get parameters => const {};

  /// Whether this rule should run when the value is `null`.
  ///
  /// Presence rules override this to return `true`.
  bool get validatesNull => false;

  /// Validates [value].
  ///
  /// Returns `true` when the value satisfies the rule, `false` otherwise.
  /// May return a [Future<bool>] for rules that need async work (e.g. remote
  /// uniqueness checks); the engine will await it.
  ///
  /// Implementations must handle unsupported types gracefully by returning
  /// `false` (or `true` when the rule is not applicable by design), never by
  /// throwing unexpected exceptions.
  FutureOr<bool> validate(Object? value, {RuleContext? context});
}
