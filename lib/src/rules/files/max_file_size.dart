import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';
import 'valtix_file_resolver.dart';

/// Validates that a file size is <= the configured maximum.
///
/// Default constructor uses megabytes to match common API usage:
/// `MaxFileSize(5)` means 5 MB.
class MaxFileSize extends Rule {
  final int bytes;

  const MaxFileSize(int megabytes, {super.message})
    : bytes = megabytes * 1024 * 1024;

  const MaxFileSize.bytes(this.bytes, {super.message});

  const MaxFileSize.kilobytes(int kilobytes, {super.message})
    : bytes = kilobytes * 1024;

  const MaxFileSize.megabytes(int megabytes, {super.message})
    : bytes = megabytes * 1024 * 1024;

  @override
  String get name => 'max_file_size';

  @override
  String get message => 'The :attribute field must not be larger than :max MB.';

  @override
  Map<String, Object?> get parameters => {
    'max': _formatMb(bytes),
    'max_bytes': bytes,
  };

  static String _formatMb(int bytes) {
    final mb = bytes / (1024 * 1024);
    if (mb == mb.roundToDouble()) return mb.toStringAsFixed(0);
    return mb
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    try {
      final file = ValtixFileResolver.resolveSync(value);
      if (file == null) return false;
      return file.size <= bytes;
    } on StateError {
      rethrow;
    } catch (_) {
      return false;
    }
  }
}
