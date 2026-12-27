import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';
import 'valtix_file_resolver.dart';

/// Validates that the value represents a valid/resolvable file.
///
/// The value can be a [ValtixFile] or any type supported by a registered
/// [ValtixFileResolver] converter (for example an IO path/File adapter).
class File extends Rule {
  const File({super.message});

  @override
  String get name => 'file';

  @override
  String get message => 'The :attribute field must be a valid file.';

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    try {
      final file = ValtixFileResolver.resolveSync(value);
      if (file == null) return false;
      if (file.name.trim().isEmpty) return false;
      if (file.size < 0) return false;
      return true;
    } on StateError {
      rethrow;
    } catch (_) {
      return false;
    }
  }
}
