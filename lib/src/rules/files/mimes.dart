import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';
import 'file_rule_utils.dart';
import 'valtix_file_resolver.dart';

/// Validates that a file's extension is in the allowed list.
///
/// Example: `Mimes(['jpg', 'png', 'pdf'])`.
///
/// This check is extension-based (name). For declared MIME validation use
/// [Mimetypes]. For stronger safety, combine with [Image] or content checks.
class Mimes extends Rule {
  final List<String> allowed;

  const Mimes(this.allowed, {super.message});

  @override
  String get name => 'mimes';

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
      return FileRuleUtils.hasAllowedExtension(file, allowed);
    } on StateError {
      rethrow;
    } catch (_) {
      return false;
    }
  }
}
