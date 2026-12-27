import 'dart:async';

import 'valtix_file.dart';

/// Converts an arbitrary value into a [ValtixFile].
///
/// Return `null` when the converter does not handle the value.
typedef ValtixFileConverter = FutureOr<ValtixFile?> Function(Object? value);

/// Resolves values used by file/image validation rules.
///
/// Built-in support:
/// - [ValtixFile] instances
///
/// Additional converters can be registered globally for platform/framework types
/// (for example XFile, PlatformFile, or web file wrappers) without coupling the
/// core package to those libraries.
class ValtixFileResolver {
  ValtixFileResolver._();

  static final List<ValtixFileConverter> _converters = [];

  /// Registers a global converter. Converters are tried in registration order.
  static void register(ValtixFileConverter converter) {
    _converters.add(converter);
  }

  /// Removes all registered converters.
  static void reset() {
    _converters.clear();
  }

  /// Resolves [value] as a [ValtixFile].
  static Future<ValtixFile?> resolve(Object? value) async {
    if (value == null) return null;
    if (value is ValtixFile) return value;
    for (final converter in List<ValtixFileConverter>.of(_converters)) {
      final result = await converter(value);
      if (result != null) return result;
    }
    return null;
  }

  /// Resolves [value] synchronously.
  ///
  /// Throws [StateError] if a matching converter returns a [Future].
  static ValtixFile? resolveSync(Object? value) {
    if (value == null) return null;
    if (value is ValtixFile) return value;
    for (final converter in List<ValtixFileConverter>.of(_converters)) {
      final result = converter(value);
      if (result is Future<ValtixFile?>) {
        throw StateError(
          'File resolution for ${value.runtimeType} is async. '
          'Use validate() or register a sync converter.',
        );
      }
      if (result != null) return result;
    }
    return null;
  }
}
