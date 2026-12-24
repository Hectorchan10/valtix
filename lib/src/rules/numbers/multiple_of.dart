import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the numeric value is a multiple of [factor].
///
/// Returns `true` for `null`. Returns `false` for non-numeric values or when
/// [factor] is zero.
class MultipleOf extends Rule {
  final num factor;

  /// Creates a [MultipleOf] rule.
  const MultipleOf(this.factor, {super.message});

  @override
  String get name => 'multiple_of';

  @override
  String get message => 'The :attribute field must be a multiple of :factor.';

  @override
  Map<String, Object?> get parameters => {'factor': factor};

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (factor == 0) return false;
    final number = _toNum(value);
    if (number == null || !number.isFinite) return false;
    final remainder = number % factor;
    // Handle floating point drift.
    return remainder == 0 || (remainder - factor).abs() < 1e-10;
  }

  num? _toNum(Object value) {
    if (value is num) return value;
    if (value is String) return num.tryParse(value.trim());
    return null;
  }
}
