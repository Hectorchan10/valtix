import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';

/// Validates that the value is contained in [allowed].
///
/// Uses `==` equality. Returns `true` for `null`.
class In extends Rule {
  final List<Object?> allowed;

  /// Creates a [In] rule.
  const In(this.allowed, {super.message});

  @override
  String get name => 'in';

  @override
  String get message => 'The selected :attribute is invalid.';

  @override
  Map<String, Object?> get parameters => {'allowed': allowed};

  @override
  FutureOr<bool> validate(Object? value, {RuleContext? context}) {
    if (value == null) return true;
    return allowed.contains(value);
  }
}
