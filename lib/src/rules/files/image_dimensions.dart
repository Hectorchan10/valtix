import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';
import 'file_rule_utils.dart';
import 'valtix_file_resolver.dart';

/// Validates image dimensions (width/height).
///
/// Supports common formats where dimensions can be parsed safely (PNG, JPEG,
/// GIF, BMP, WEBP). For unsupported formats, validation fails because
/// dimensions cannot be verified.
class ImageDimensions extends Rule {
  final int? minWidth;
  final int? maxWidth;
  final int? minHeight;
  final int? maxHeight;
  final int? width;
  final int? height;

  const ImageDimensions({
    this.minWidth,
    this.maxWidth,
    this.minHeight,
    this.maxHeight,
    this.width,
    this.height,
    super.message,
  });

  @override
  String get name => 'image_dimensions';

  @override
  String get message => 'The :attribute field has invalid image dimensions.';

  @override
  bool get isAsync => true;

  @override
  Map<String, Object?> get parameters => {
    if (minWidth != null) 'min_width': minWidth,
    if (maxWidth != null) 'max_width': maxWidth,
    if (minHeight != null) 'min_height': minHeight,
    if (maxHeight != null) 'max_height': maxHeight,
    if (width != null) 'width': width,
    if (height != null) 'height': height,
  };

  @override
  Future<bool> validate(Object? value, {RuleContext? context}) async {
    if (value == null) return true;
    try {
      final file = await ValtixFileResolver.resolve(value);
      if (file == null) return false;
      final dims = await FileRuleUtils.readDimensions(file);
      if (dims == null) return false;

      if (width != null && dims.width != width) return false;
      if (height != null && dims.height != height) return false;
      if (minWidth != null && dims.width < minWidth!) return false;
      if (maxWidth != null && dims.width > maxWidth!) return false;
      if (minHeight != null && dims.height < minHeight!) return false;
      if (maxHeight != null && dims.height > maxHeight!) return false;
      return true;
    } catch (_) {
      return false;
    }
  }
}
