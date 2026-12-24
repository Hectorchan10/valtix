import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the value is a valid IP address (IPv4 or IPv6).
///
/// Use [Ip.v4] or [Ip.v6] to restrict the version.
/// Returns `true` for `null`, `false` for non-string values.
class Ip extends Rule {
  final int? version;

  /// Creates an [Ip] rule.
  ///
  /// When [version] is null, both IPv4 and IPv6 are accepted.
  const Ip({this.version, super.message});

  /// Creates an [Ip] rule that accepts only IPv4 addresses.
  const Ip.v4({super.message}) : version = 4;

  /// Creates an [Ip] rule that accepts only IPv6 addresses.
  const Ip.v6({super.message}) : version = 6;

  static final RegExp _ipv4 = RegExp(
    r'^(?:(?:25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)\.){3}(?:25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)$',
  );

  @override
  String get name => version == 4
      ? 'ipv4'
      : version == 6
      ? 'ipv6'
      : 'ip';

  @override
  String get message => switch (version) {
    4 => 'The :attribute field must be a valid IPv4 address.',
    6 => 'The :attribute field must be a valid IPv6 address.',
    _ => 'The :attribute field must be a valid IP address.',
  };

  @override
  Map<String, Object?> get parameters => {
    if (version != null) 'version': version,
  };

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    if (value is! String) return false;
    return switch (version) {
      4 => _isIpv4(value),
      6 => _isIpv6(value),
      _ => _isIpv4(value) || _isIpv6(value),
    };
  }

  static bool _isIpv4(String value) => _ipv4.hasMatch(value);

  static bool _isIpv6(String value) {
    // Handle IPv4-mapped suffix like ::ffff:127.0.0.1
    var input = value;
    final lastColon = input.lastIndexOf(':');
    if (lastColon != -1 && input.substring(lastColon + 1).contains('.')) {
      final ipv4Part = input.substring(lastColon + 1);
      if (!_isIpv4(ipv4Part)) return false;
      input = '${input.substring(0, lastColon)}:0:0';
    }

    final parts = input.split('::');
    if (parts.length > 2) return false;

    if (parts.length == 2) {
      final left = parts[0].isEmpty ? <String>[] : parts[0].split(':');
      final right = parts[1].isEmpty ? <String>[] : parts[1].split(':');
      if (left.any((p) => p.isEmpty) || right.any((p) => p.isEmpty)) {
        return false;
      }
      final total = left.length + right.length;
      if (total > 7) return false;
      return [...left, ...right].every(_isHextet);
    }

    final groups = input.split(':');
    if (groups.length != 8) return false;
    return groups.every(_isHextet);
  }

  static final RegExp _hextetPattern = RegExp(r'^[0-9a-fA-F]+$');

  static bool _isHextet(String value) {
    if (value.isEmpty || value.length > 4) return false;
    return _hextetPattern.hasMatch(value);
  }
}
