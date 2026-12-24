import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the value is a valid URL with an http or https scheme.
///
/// Returns `true` for `null`, `false` for non-string values.
class Url extends Rule {
  /// Creates a [Url] rule.
  const Url({
    this.schemes = const ['http', 'https'],
    this.requireHost = true,
    super.message,
  });

  /// Allowed URL schemes. Defaults to `http` and `https`.
  final List<String> schemes;

  /// Whether a host is required.
  final bool requireHost;

  @override
  String get name => 'url';

  @override
  String get message => 'The :attribute field must be a valid URL.';

  @override
  Map<String, Object?> get parameters => {
    'schemes': schemes,
    'requireHost': requireHost,
  };

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is! String) return false;
    final uri = Uri.tryParse(value);
    if (uri == null) return false;
    if (!uri.hasScheme || !schemes.contains(uri.scheme.toLowerCase())) {
      return false;
    }
    if (requireHost && (uri.host.isEmpty)) return false;
    return true;
  }
}
