// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'dart:io' as io;

import 'valtix_file.dart';
import 'valtix_file_resolver.dart';

/// IO-backed [ValtixFile] for Dart/Flutter IO platforms.
class IoValtixFile implements ValtixFile {
  final io.File _file;

  @override
  final String name;

  @override
  final String? mimeType;

  int? _size;

  IoValtixFile._(this._file, {required this.name, this.mimeType, int? size})
    : _size = size;

  /// Wraps an existing [io.File].
  factory IoValtixFile.fromFile(
    io.File file, {
    String? name,
    String? mimeType,
  }) {
    final resolvedName = name ?? _nameFromPath(file.path);
    return IoValtixFile._(file, name: resolvedName, mimeType: mimeType);
  }

  /// Creates a file wrapper from a local path.
  static IoValtixFile fromPath(String path, {String? name, String? mimeType}) {
    return IoValtixFile.fromFile(io.File(path), name: name, mimeType: mimeType);
  }

  static String _nameFromPath(String path) {
    final normalized = path.replaceAll('\\', '/');
    final parts = normalized.split('/');
    return parts.isEmpty || parts.last.isEmpty ? path : parts.last;
  }

  @override
  int get size => _size ??= _file.lengthSync();

  @override
  Future<List<int>> readAsBytes() async {
    final bytes = await _file.readAsBytes();
    _size = bytes.length;
    return bytes;
  }

  @override
  Future<List<int>> readHeader([int maxBytes = 64]) async {
    final raf = await _file.open();
    try {
      final bytes = await raf.read(maxBytes);
      return bytes;
    } finally {
      await raf.close();
    }
  }
}

bool _registered = false;

/// Registers IO adapters for [io.File] and local path [String] values.
///
/// Call once at app startup on IO platforms when you want file rules to accept
/// `dart:io` `File` objects or path strings directly.
void registerIoValtixFileAdapters() {
  if (_registered) return;
  _registered = true;
  ValtixFileResolver.register((value) {
    if (value is io.File) return IoValtixFile.fromFile(value);
    return null;
  });
  ValtixFileResolver.register((value) {
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return null;
      // Treat as a local path only when it looks like a path/file reference.
      // Avoid converting arbitrary text values.
      final looksLikePath =
          trimmed.contains('/') ||
          trimmed.contains('\\') ||
          RegExp(r'^[A-Za-z0-9._-]+\.[A-Za-z0-9]+$').hasMatch(trimmed);
      if (!looksLikePath) return null;
      final file = io.File(trimmed);
      if (file.existsSync()) return IoValtixFile.fromFile(file);
      return null;
    }
    return null;
  });
}
