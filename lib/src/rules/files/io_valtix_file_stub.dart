import 'dart:async';

import 'valtix_file.dart';

/// IO-backed [ValtixFile] (unsupported on this platform).
class IoValtixFile implements ValtixFile {
  IoValtixFile._();

  /// Creates a file wrapper from a local path.
  static IoValtixFile fromPath(String path, {String? name, String? mimeType}) {
    throw UnsupportedError(
      'IoValtixFile is not supported on this platform. '
      'Use MemoryValtixFile or register a platform-specific converter.',
    );
  }

  @override
  String get name => throw UnsupportedError('IoValtixFile is not supported.');

  @override
  String? get mimeType => null;

  @override
  int get size => 0;

  @override
  Future<List<int>> readAsBytes() =>
      throw UnsupportedError('IoValtixFile is not supported.');

  @override
  Future<List<int>> readHeader([int maxBytes = 64]) =>
      throw UnsupportedError('IoValtixFile is not supported.');
}

/// Registers IO file adapters (no-op on unsupported platforms).
void registerIoValtixFileAdapters() {}
