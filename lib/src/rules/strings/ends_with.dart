import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the string ends with [suffix].
///
/// Returns `true` for `null`, `false` for non-string values.
class EndsWith extends Rule {
  final String suffix;

  /// Creates a [EndsWith] rule.
  const EndsWith(this.suffix, {super.message});

  @override
  String get name => 'ends_with';

  @override
  String get message => 'The :attribute field must end with :suffix.';

  @override
  Map<String, Object?> get parameters => {'suffix': suffix};

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is! String) return false;
    return value.endsWith(suffix);
  }
}
