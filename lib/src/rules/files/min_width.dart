import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';
import 'file_rule_utils.dart';
import 'valtix_file_resolver.dart';

/// Validates that an image width is >= [min].
class MinWidth extends Rule {
  final int min;
  const MinWidth(this.min, {super.message});

  @override
  String get name => 'min_width';

  @override
  String get message => 'The :attribute field width must be at least :min.';

  @override
  bool get isAsync => true;

  @override
  Map<String, Object?> get parameters => {'min': min, 'min_width': min};

  @override
  Future<bool> validate(Object? value, {RuleContext? context}) async {
    if (value == null) return true;
    try {
      final file = await ValtixFileResolver.resolve(value);
      if (file == null) return false;
      final dims = await FileRuleUtils.readDimensions(file);
      if (dims == null) return false;
      return dims.width >= min;
    } catch (_) {
      return false;
    }
  }
}
