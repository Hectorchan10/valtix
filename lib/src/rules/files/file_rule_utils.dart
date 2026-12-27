import 'valtix_file.dart';

class FileRuleUtils {
  const FileRuleUtils._();

  static String? extensionOf(String name) {
    final normalized = name.replaceAll('\\', '/');
    final base = normalized.split('/').last;
    final dot = base.lastIndexOf('.');
    if (dot <= 0 || dot == base.length - 1) return null;
    return base.substring(dot + 1).toLowerCase();
  }

  static String normalizeExtension(String ext) {
    final e = ext.trim().toLowerCase();
    return e.startsWith('.') ? e.substring(1) : e;
  }

  static String? normalizeMime(String? mime) {
    if (mime == null) return null;
    final trimmed = mime.trim().toLowerCase();
    if (trimmed.isEmpty) return null;
    return trimmed.split(';').first.trim();
  }

  static bool hasAllowedExtension(ValtixFile file, List<String> allowed) {
    final ext = extensionOf(file.name);
    if (ext == null) return false;
    final set = allowed.map(normalizeExtension).toSet();
    return set.contains(ext);
  }

  static bool hasAllowedMime(ValtixFile file, List<String> allowed) {
    final mime = normalizeMime(file.mimeType);
    if (mime == null) return false;
    final set = allowed.map((e) => e.trim().toLowerCase()).toSet();
    if (set.contains(mime)) return true;
    // Support wildcard like image/*.
    for (final a in set) {
      if (a.endsWith('/*')) {
        final prefix = a.substring(0, a.length - 1); // keeps slash
        if (mime.startsWith(prefix)) return true;
      }
    }
    return false;
  }

  static const Map<String, Set<String>> mimeToExtensions = {
    'image/jpeg': {'jpg', 'jpeg'},
    'image/png': {'png'},
    'image/gif': {'gif'},
    'image/webp': {'webp'},
    'image/bmp': {'bmp'},
    'image/x-ms-bmp': {'bmp'},
    'image/tiff': {'tif', 'tiff'},
    'image/svg+xml': {'svg'},
    'image/heic': {'heic'},
    'image/heif': {'heif'},
    'image/avif': {'avif'},
    'application/pdf': {'pdf'},
    'text/plain': {'txt'},
    'text/csv': {'csv'},
    'application/json': {'json'},
    'application/xml': {'xml'},
    'text/xml': {'xml'},
    'application/zip': {'zip'},
    'application/x-zip-compressed': {'zip'},
    'application/gzip': {'gz'},
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document': {
      'docx',
    },
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet': {
      'xlsx',
    },
    'application/msword': {'doc'},
    'application/vnd.ms-excel': {'xls'},
  };

  static bool mimeMatchesExtension(String? mimeType, String? extension) {
    final mime = normalizeMime(mimeType);
    final ext = extension == null ? null : normalizeExtension(extension);
    if (mime == null || ext == null) return true; // nothing to compare
    final allowed = mimeToExtensions[mime];
    if (allowed == null) return true; // unknown mapping: don't over-reject
    return allowed.contains(ext);
  }

  static String? detectImageType(List<int> bytes) {
    if (bytes.length < 3) return null;
    // JPEG
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'jpeg';
    }
    // PNG
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A) {
      return 'png';
    }
    // GIF87a/GIF89a
    if (bytes.length >= 6 &&
        bytes[0] == 0x47 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x38 &&
        (bytes[4] == 0x37 || bytes[4] == 0x39) &&
        bytes[5] == 0x61) {
      return 'gif';
    }
    // WEBP: RIFF....WEBP
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'webp';
    }
    // BMP
    if (bytes.length >= 2 && bytes[0] == 0x42 && bytes[1] == 0x4D) {
      return 'bmp';
    }
    // TIFF
    if (bytes.length >= 4 &&
        ((bytes[0] == 0x49 &&
                bytes[1] == 0x49 &&
                bytes[2] == 0x2A &&
                bytes[3] == 0x00) ||
            (bytes[0] == 0x4D &&
                bytes[1] == 0x4D &&
                bytes[2] == 0x00 &&
                bytes[3] == 0x2A))) {
      return 'tiff';
    }
    // ICO
    if (bytes.length >= 4 &&
        bytes[0] == 0x00 &&
        bytes[1] == 0x00 &&
        bytes[2] == 0x01 &&
        bytes[3] == 0x00) {
      return 'ico';
    }
    // ISOBMFF (AVIF/HEIC/HEIF)
    if (bytes.length >= 12 &&
        bytes[4] == 0x66 &&
        bytes[5] == 0x74 &&
        bytes[6] == 0x79 &&
        bytes[7] == 0x70) {
      final brand = String.fromCharCodes(bytes.sublist(8, 12)).toLowerCase();
      if (brand == 'avif' || brand == 'avis') return 'avif';
      if (brand == 'heic' ||
          brand == 'heix' ||
          brand == 'hevc' ||
          brand == 'hevx') {
        return 'heic';
      }
      if (brand == 'mif1' || brand == 'msf1' || brand == 'heif') return 'heif';
    }
    return null;
  }

  static bool looksLikeImage(List<int> bytes) => detectImageType(bytes) != null;

  static bool looksLikeSvg(List<int> bytes) {
    // Simple text-based SVG sniff (bounded). SVG is XML/text.
    final limit = bytes.length < 512 ? bytes.length : 512;
    final head = String.fromCharCodes(bytes.sublist(0, limit)).toLowerCase();
    return head.contains('<svg') && head.contains('<');
  }

  /// Reads image dimensions from a file. Reads a bounded header first, then
  /// falls back to full bytes for formats where markers may appear later (JPEG).
  static Future<ImageSizeInfo?> readDimensions(ValtixFile file) async {
    final header = await file.readHeader(131072);
    var dims = readImageDimensions(header);
    if (dims == null) {
      final detected = detectImageType(header);
      if (detected == 'jpeg' || detected == null) {
        final full = await file.readAsBytes();
        dims = readImageDimensions(full);
      }
    }
    return dims;
  }

  static ImageSizeInfo? readImageDimensions(List<int> bytes) {
    final type = detectImageType(bytes);
    switch (type) {
      case 'png':
        return _pngDimensions(bytes);
      case 'gif':
        return _gifDimensions(bytes);
      case 'bmp':
        return _bmpDimensions(bytes);
      case 'jpeg':
        return _jpegDimensions(bytes);
      case 'webp':
        return _webpDimensions(bytes);
      default:
        return null;
    }
  }

  static ImageSizeInfo? _pngDimensions(List<int> bytes) {
    if (bytes.length < 24) return null;
    final w = _readUint32BE(bytes, 16);
    final h = _readUint32BE(bytes, 20);
    if (w <= 0 || h <= 0) return null;
    return ImageSizeInfo(width: w, height: h);
  }

  static ImageSizeInfo? _gifDimensions(List<int> bytes) {
    if (bytes.length < 10) return null;
    final w = _readUint16LE(bytes, 6);
    final h = _readUint16LE(bytes, 8);
    if (w <= 0 || h <= 0) return null;
    return ImageSizeInfo(width: w, height: h);
  }

  static ImageSizeInfo? _bmpDimensions(List<int> bytes) {
    if (bytes.length < 26) return null;
    final w = _readInt32LE(bytes, 18);
    final hRaw = _readInt32LE(bytes, 22);
    final h = hRaw < 0 ? -hRaw : hRaw;
    if (w <= 0 || h <= 0) return null;
    return ImageSizeInfo(width: w, height: h);
  }

  static ImageSizeInfo? _jpegDimensions(List<int> bytes) {
    // Parse JPEG markers to SOF.
    var i = 2; // skip SOI
    while (i + 9 < bytes.length) {
      if (bytes[i] != 0xFF) {
        i++;
        continue;
      }
      var marker = bytes[i + 1];
      while (marker == 0xFF && i + 2 < bytes.length) {
        i++;
        marker = bytes[i + 1];
      }
      i += 2;
      if (marker == 0xD8 || marker == 0xD9) continue; // SOI/EOI
      if (marker >= 0xD0 && marker <= 0xD7) continue; // RSTn no length
      if (i + 2 > bytes.length) break;
      final len = _readUint16BE(bytes, i);
      if (len < 2 || i + len > bytes.length) break;
      final isSof =
          (marker >= 0xC0 && marker <= 0xC3) ||
          (marker >= 0xC5 && marker <= 0xC7) ||
          (marker >= 0xC9 && marker <= 0xCB) ||
          (marker >= 0xCD && marker <= 0xCF);
      if (isSof) {
        if (len < 7) return null;
        final h = _readUint16BE(bytes, i + 3);
        final w = _readUint16BE(bytes, i + 5);
        if (w <= 0 || h <= 0) return null;
        return ImageSizeInfo(width: w, height: h);
      }
      i += len;
    }
    return null;
  }

  static ImageSizeInfo? _webpDimensions(List<int> bytes) {
    if (bytes.length < 30) return null;
    // VP8X
    if (bytes[12] == 0x56 &&
        bytes[13] == 0x50 &&
        bytes[14] == 0x38 &&
        bytes[15] == 0x58) {
      if (bytes.length < 30) return null;
      final w = 1 + bytes[24] + (bytes[25] << 8) + (bytes[26] << 16);
      final h = 1 + bytes[27] + (bytes[28] << 8) + (bytes[29] << 16);
      if (w <= 0 || h <= 0) return null;
      return ImageSizeInfo(width: w, height: h);
    }
    // VP8 lossy
    if (bytes[12] == 0x56 &&
        bytes[13] == 0x50 &&
        bytes[14] == 0x38 &&
        bytes[15] == 0x20) {
      // Scan for frame tag 0x9D 0x01 0x2A
      for (var i = 20; i + 6 < bytes.length; i++) {
        if (bytes[i] == 0x9D && bytes[i + 1] == 0x01 && bytes[i + 2] == 0x2A) {
          final w = _readUint16LE(bytes, i + 3) & 0x3FFF;
          final h = _readUint16LE(bytes, i + 5) & 0x3FFF;
          if (w > 0 && h > 0) return ImageSizeInfo(width: w, height: h);
        }
      }
    }
    // VP8L lossless
    if (bytes[12] == 0x56 &&
        bytes[13] == 0x50 &&
        bytes[14] == 0x38 &&
        bytes[15] == 0x4C) {
      if (bytes.length < 25) return null;
      if (bytes[20] != 0x2F) return null;
      final bits = _readUint32LE(bytes, 21);
      final w = (bits & 0x3FFF) + 1;
      final h = ((bits >> 14) & 0x3FFF) + 1;
      if (w <= 0 || h <= 0) return null;
      return ImageSizeInfo(width: w, height: h);
    }
    return null;
  }

  static int _readUint16BE(List<int> b, int o) => (b[o] << 8) | b[o + 1];
  static int _readUint32BE(List<int> b, int o) =>
      (b[o] << 24) | (b[o + 1] << 16) | (b[o + 2] << 8) | b[o + 3];
  static int _readUint16LE(List<int> b, int o) => b[o] | (b[o + 1] << 8);
  static int _readInt32LE(List<int> b, int o) {
    final v = b[o] | (b[o + 1] << 8) | (b[o + 2] << 16) | (b[o + 3] << 24);
    return v.toSigned(32);
  }

  static int _readUint32LE(List<int> b, int o) =>
      (b[o] | (b[o + 1] << 8) | (b[o + 2] << 16) | (b[o + 3] << 24)) &
      0xFFFFFFFF;
}

class ImageSizeInfo {
  final int width;
  final int height;
  const ImageSizeInfo({required this.width, required this.height});
}
