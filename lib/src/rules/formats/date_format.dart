import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that a string date matches [format].
///
/// Supported tokens: `yyyy`, `yy`, `MM`, `dd`, `HH`, `mm`, `ss`.
/// The value is also checked for calendar validity (e.g. rejects 2024-02-30).
///
/// Returns `true` for `null`. Returns `false` for non-string values or
/// unsupported formats.
class DateFormat extends Rule {
  final String format;

  const DateFormat(this.format, {super.message});

  @override
  String get name => 'date_format';

  @override
  String get message => 'The :attribute field must match the format :format.';

  @override
  Map<String, Object?> get parameters => {'format': format};

  static final RegExp _tokenPattern = RegExp(r'yyyy|yy|MM|dd|HH|mm|ss');

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is! String) return false;
    final parsed = _parse(value, format);
    if (parsed == null) return false;
    return _isValidDate(parsed);
  }

  static Map<String, int>? _parse(String input, String format) {
    final tokenMatches = _tokenPattern.allMatches(format).toList();
    if (tokenMatches.isEmpty) return null;

    var regex = '^';
    var last = 0;
    final groups = <String>[];

    for (final match in tokenMatches) {
      regex += RegExp.escape(format.substring(last, match.start));
      final token = match.group(0)!;
      groups.add(token);
      regex += switch (token) {
        'yyyy' => r'(\d{4})',
        'yy' => r'(\d{2})',
        'MM' => r'(\d{2})',
        'dd' => r'(\d{2})',
        'HH' => r'(\d{2})',
        'mm' => r'(\d{2})',
        'ss' => r'(\d{2})',
        _ => RegExp.escape(token),
      };
      last = match.end;
    }
    regex += RegExp.escape(format.substring(last));
    regex += r'$';

    final re = RegExp(regex);
    final m = re.firstMatch(input);
    if (m == null) return null;

    final values = <String, int>{};
    for (var i = 0; i < groups.length; i++) {
      final raw = m.group(i + 1);
      if (raw == null) return null;
      values[groups[i]] = int.parse(raw);
    }
    return values;
  }

  static bool _isValidDate(Map<String, int> parts) {
    final year =
        parts['yyyy'] ?? (parts['yy'] != null ? 2000 + parts['yy']! : 2000);
    final month = parts['MM'] ?? 1;
    final day = parts['dd'] ?? 1;
    final hour = parts['HH'] ?? 0;
    final minute = parts['mm'] ?? 0;
    final second = parts['ss'] ?? 0;

    if (month < 1 || month > 12) return false;
    if (day < 1 || day > 31) return false;
    if (hour < 0 || hour > 23) return false;
    if (minute < 0 || minute > 59) return false;
    if (second < 0 || second > 59) return false;

    final dt = DateTime(year, month, day, hour, minute, second);
    return dt.year == year &&
        dt.month == month &&
        dt.day == day &&
        dt.hour == hour &&
        dt.minute == minute &&
        dt.second == second;
  }
}
