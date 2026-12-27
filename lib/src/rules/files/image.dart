import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';
import 'file_rule_utils.dart';
import 'valtix_file_resolver.dart';

/// Validates that a file is a valid image by inspecting its content.
///
/// This rule does not trust extension or declared MIME type alone. It reads
/// file headers/bytes and checks known image signatures.
class Image extends Rule {
  /// Allowed image extensions/types detected from content.
  ///
  /// When empty (default), any supported image signature is accepted.
  final List<String> allowedTypes;

  const Image({this.allowedTypes = const [], super.message});

  @override
  String get name => 'image';

  @override
  String get message => 'The :attribute field must be a valid image.';

  @override
  bool get isAsync => true;

  @override
  Map<String, Object?> get parameters => {
    if (allowedTypes.isNotEmpty) 'allowed': allowedTypes.join(', '),
  };

  @override
  Future<bool> validate(Object? value, {RuleContext? context}) async {
    if (value == null) return true;
    try {
      final file = await ValtixFileResolver.resolve(value);
      if (file == null) return false;
      if (file.size <= 0) return false;

      final header = await file.readHeader(512);
      var detected = FileRuleUtils.detectImageType(header);

      // SVG is text-based; allow only when extension/mime indicates svg and content looks like svg.
      if (detected == null) {
        final ext = FileRuleUtils.extensionOf(file.name);
        final mime = FileRuleUtils.normalizeMime(file.mimeType);
        final svgHint = ext == 'svg' || mime == 'image/svg+xml';
        if (svgHint && FileRuleUtils.looksLikeSvg(header)) {
          detected = 'svg';
        }
      }

      if (detected == null) return false;

      if (allowedTypes.isNotEmpty) {
        final normalized = allowedTypes
            .map(FileRuleUtils.normalizeExtension)
            .toSet();
        // accept jpeg/jpg alias
        final detectedNormalized = detected == 'jpeg' ? 'jpeg' : detected;
        final ok =
            normalized.contains(detectedNormalized) ||
            (detectedNormalized == 'jpeg' && normalized.contains('jpg')) ||
            (detectedNormalized == 'jpg' && normalized.contains('jpeg'));
        if (!ok) return false;
      }

      // If declared mime/extension exists, reject obvious mismatches.
      final ext = FileRuleUtils.extensionOf(file.name);
      if (ext != null && ext.isNotEmpty) {
        final extNorm = FileRuleUtils.normalizeExtension(ext);
        const extToTypes = {
          'jpg': {'jpeg'},
          'jpeg': {'jpeg'},
          'png': {'png'},
          'gif': {'gif'},
          'webp': {'webp'},
          'bmp': {'bmp'},
          'tif': {'tiff'},
          'tiff': {'tiff'},
          'ico': {'ico'},
          'avif': {'avif'},
          'heic': {'heic', 'heif'},
          'heif': {'heif', 'heic'},
          'svg': {'svg'},
        };
        final expected = extToTypes[extNorm];
        if (expected != null && !expected.contains(detected)) {
          return false;
        }
      }

      final mime = FileRuleUtils.normalizeMime(file.mimeType);
      if (mime != null) {
        const mimeToTypes = {
          'image/jpeg': {'jpeg'},
          'image/png': {'png'},
          'image/gif': {'gif'},
          'image/webp': {'webp'},
          'image/bmp': {'bmp'},
          'image/x-ms-bmp': {'bmp'},
          'image/tiff': {'tiff'},
          'image/x-icon': {'ico'},
          'image/vnd.microsoft.icon': {'ico'},
          'image/avif': {'avif'},
          'image/heic': {'heic', 'heif'},
          'image/heif': {'heif', 'heic'},
          'image/svg+xml': {'svg'},
        };
        final expected = mimeToTypes[mime];
        if (expected != null && !expected.contains(detected)) {
          return false;
        }
      }

      return true;
    } catch (_) {
      return false;
    }
  }
}
