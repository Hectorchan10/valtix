import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the string starts with [prefix].
///
/// Returns `true` for `null`, `false` for non-string values.
class StartsWith extends Rule {
  final String prefix;

  /// Creates a [StartsWith] rule.
  const StartsWith(this.prefix, {super.message});

  @override
  String get name => 'starts_with';

  @override
  String get message => 'The :attribute field must start with :prefix.';

  @override
  Map<String, Object?> get parameters => {'prefix': prefix};

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is! String) return false;
    return value.startsWith(prefix);
  }
}
