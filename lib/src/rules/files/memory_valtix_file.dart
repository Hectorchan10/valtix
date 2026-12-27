import 'dart:async';

import 'valtix_file.dart';

/// In-memory [ValtixFile] implementation.
///
/// Useful for tests, web uploads, and already-buffered bytes.
class MemoryValtixFile implements ValtixFile {
  final List<int> _bytes;

  @override
  final String name;

  @override
  final String? mimeType;

  @override
  final int size;

  MemoryValtixFile({
    required this.name,
    required List<int> bytes,
    this.mimeType,
  }) : _bytes = List<int>.unmodifiable(bytes),
       size = bytes.length;

  @override
  Future<List<int>> readAsBytes() async => _bytes;

  @override
  Future<List<int>> readHeader([int maxBytes = 64]) async {
    if (_bytes.length <= maxBytes) return _bytes;
    return _bytes.sublist(0, maxBytes);
  }
}
