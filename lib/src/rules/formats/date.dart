import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the value is a valid date.
///
/// Accepts [DateTime] values and strings parseable by [DateTime.tryParse].
/// For ISO-style date strings (`yyyy-MM-dd...`), calendar components are
/// verified to prevent rollover acceptance (e.g. `2026-02-30`).
///
/// Returns `true` for `null`.
class Date extends Rule {
  /// Creates a [Date] rule.
  const Date({super.message});

  static final RegExp _isoDatePrefix = RegExp(r'^(\d{4})-(\d{2})-(\d{2})');

  @override
  String get name => 'date';

  @override
  String get message => 'The :attribute field must be a valid date.';

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is DateTime) return true;
    if (value is! String) return false;

    final input = value.trim();
    final parsed = DateTime.tryParse(input);
    if (parsed == null) return false;

    final match = _isoDatePrefix.firstMatch(input);
    if (match != null) {
      final year = int.parse(match.group(1)!);
      final month = int.parse(match.group(2)!);
      final day = int.parse(match.group(3)!);
      if (parsed.year != year || parsed.month != month || parsed.day != day) {
        return false;
      }
    }
    return true;
  }
}
