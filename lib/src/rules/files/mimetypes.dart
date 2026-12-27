import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';
import 'file_rule_utils.dart';
import 'valtix_file_resolver.dart';

/// Validates a file's declared MIME type.
///
/// Note: declared MIME type can be spoofed. Combine with [Image], [Mimes] or
/// content inspection when security matters.
class Mimetypes extends Rule {
  final List<String> allowed;

  const Mimetypes(this.allowed, {super.message});

  @override
  String get name => 'mimetypes';

  @override
  String get message => 'The :attribute field must be a file of type: :values.';

  @override
  Map<String, Object?> get parameters => {
    'values': allowed.join(', '),
    'allowed': allowed.join(', '),
  };

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    try {
      final file = ValtixFileResolver.resolveSync(value);
      if (file == null) return false;
      return FileRuleUtils.hasAllowedMime(file, allowed);
    } on StateError {
      rethrow;
    } catch (_) {
      return false;
    }
  }
}
