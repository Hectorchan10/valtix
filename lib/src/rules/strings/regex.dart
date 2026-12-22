import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the string matches a regular expression [pattern].
///
/// Returns `true` for `null`, `false` for non-string values.
class Regex extends Rule {
  final String pattern;
  final bool caseSensitive;
  final bool multiLine;
  final bool dotAll;
  final bool unicode;

  const Regex(
    this.pattern, {
    this.caseSensitive = true,
    this.multiLine = false,
    this.dotAll = false,
    this.unicode = false,
    super.message,
  });

  RegExp get _regExp => RegExp(
    pattern,
    caseSensitive: caseSensitive,
    multiLine: multiLine,
    dotAll: dotAll,
    unicode: unicode,
  );

  @override
  String get name => 'regex';

  @override
  String get message => 'The :attribute field format is invalid.';

  @override
  Map<String, Object?> get parameters => {'pattern': pattern};

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is! String) return false;
    return _regExp.hasMatch(value);
  }
}
