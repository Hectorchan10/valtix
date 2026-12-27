import 'dart:async';

/// A platform-agnostic file abstraction used by Valtix file/image rules.
///
/// Implementations may wrap local files, in-memory uploads, browser-picked
/// files, or HTTP multipart uploads. The core validation engine never depends
/// on `dart:io` or Flutter.
abstract interface class ValtixFile {
  /// File name including extension when available (e.g. `photo.png`).
  String get name;

  /// Declared MIME type when available (e.g. `image/png`).
  ///
  /// This value may come from the client/platform and must not be trusted as
  /// proof of the file's real content.
  String? get mimeType;

  /// File size in bytes.
  int get size;

  /// Reads file bytes.
  ///
  /// Implementations should avoid unnecessary work. Rules that only need file
  /// headers should prefer [readHeader].
  Future<List<int>> readAsBytes();

  /// Reads up to [maxBytes] from the beginning of the file.
  ///
  /// Default implementation reads full bytes and slices; adapters backed by
  /// real files/streams can override this to avoid loading the whole file.
  Future<List<int>> readHeader([int maxBytes = 64]) async {
    final bytes = await readAsBytes();
    if (bytes.length <= maxBytes) return bytes;
    return bytes.sublist(0, maxBytes);
  }
}
