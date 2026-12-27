import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';
import 'valtix_file_resolver.dart';

/// Validates that a file size is >= the configured minimum.
///
/// Default constructor uses megabytes: `MinFileSize(1)` means 1 MB.
class MinFileSize extends Rule {
  final int bytes;

  const MinFileSize(int megabytes, {super.message})
    : bytes = megabytes * 1024 * 1024;

  const MinFileSize.bytes(this.bytes, {super.message});

  const MinFileSize.kilobytes(int kilobytes, {super.message})
    : bytes = kilobytes * 1024;

  const MinFileSize.megabytes(int megabytes, {super.message})
    : bytes = megabytes * 1024 * 1024;

  @override
  String get name => 'min_file_size';

  @override
  String get message => 'The :attribute field must be at least :min MB.';

  @override
  Map<String, Object?> get parameters => {
    'min': _formatMb(bytes),
    'min_bytes': bytes,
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
      return file.size >= bytes;
    } on StateError {
      rethrow;
    } catch (_) {
      return false;
    }
  }
}
