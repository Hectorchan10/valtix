import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';
import 'file_rule_utils.dart';
import 'valtix_file_resolver.dart';

/// Validates that a file's extension is allowed.
///
/// This is an explicit extension-based check. It is equivalent in behavior to
/// [Mimes] but named for clarity.
class Extensions extends Rule {
  final List<String> allowed;

  const Extensions(this.allowed, {super.message});

  @override
  String get name => 'extensions';

  @override
  String get message =>
      'The :attribute field must have one of these extensions: :values.';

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
