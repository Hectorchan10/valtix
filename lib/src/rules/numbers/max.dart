import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that a value does not exceed a maximum size/value.
///
/// Behavior depends on the value type:
/// - [String]: character count (runes) must be <= [max]
/// - [num]: numeric value must be <= [max]
/// - [Iterable]: element count must be <= [max]
/// - [Map]: entry count must be <= [max]
///
/// Returns `false` for unsupported types. Returns `true` for `null`.
class Max extends Rule {
  final num max;

  /// Creates a [Max] rule.
  const Max(this.max, {super.message});

  @override
  String get name => 'max';

  @override
  String get message => 'The :attribute field must not be greater than :max.';

  @override
  Map<String, Object?> get parameters => {'max': max};

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is String) return value.runes.length <= max;
    if (value is num) return value <= max;
    if (value is Iterable) return value.length <= max;
    if (value is Map) return value.length <= max;
    return false;
  }
}
