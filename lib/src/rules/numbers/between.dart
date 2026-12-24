import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that a value falls within an inclusive range [min]..[max].
///
/// Behavior depends on the value type:
/// - [String]: character count (runes) must be within the range
/// - [num]: numeric value must be within the range
/// - [Iterable]: element count must be within the range
/// - [Map]: entry count must be within the range
///
/// Returns `false` for unsupported types. Returns `true` for `null`.
class Between extends Rule {
  final num min;
  final num max;

  /// Creates a [Between] rule.
  const Between(this.min, this.max, {super.message});

  @override
  String get name => 'between';

  @override
  String get message => 'The :attribute field must be between :min and :max.';

  @override
  Map<String, Object?> get parameters => {'min': min, 'max': max};

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is String) {
      final length = value.runes.length;
      return length >= min && length <= max;
    }
    if (value is num) return value >= min && value <= max;
    if (value is Iterable) {
      final length = value.length;
      return length >= min && length <= max;
    }
    if (value is Map) {
      final length = value.length;
      return length >= min && length <= max;
    }
    return false;
  }
}
