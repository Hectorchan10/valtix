import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that a value meets a minimum size/value.
///
/// Behavior depends on the value type:
/// - [String]: character count (runes) must be >= [min]
/// - [num]: numeric value must be >= [min]
/// - [Iterable]: element count must be >= [min]
/// - [Map]: entry count must be >= [min]
///
/// Returns `false` for unsupported types. Returns `true` for `null`.
class Min extends Rule {
  final num min;

  /// Creates a [Min] rule.
  const Min(this.min, {super.message});

  @override
  String get name => 'min';

  @override
  String get message => 'The :attribute field must be at least :min.';

  @override
  Map<String, Object?> get parameters => {'min': min};

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is String) return value.runes.length >= min;
    if (value is num) return value >= min;
    if (value is Iterable) return value.length >= min;
    if (value is Map) return value.length >= min;
    return false;
  }
}
