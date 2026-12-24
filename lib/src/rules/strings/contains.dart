import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the string contains [needle].
///
/// Returns `true` for `null`, `false` for non-string values.
class Contains extends Rule {
  final String needle;

  /// Creates a [Contains] rule.
  const Contains(this.needle, {super.message});

  @override
  String get name => 'contains';

  @override
  String get message => 'The :attribute field must contain ":needle".';

  @override
  Map<String, Object?> get parameters => {'needle': needle};

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is! String) return false;
    return value.contains(needle);
  }
}
