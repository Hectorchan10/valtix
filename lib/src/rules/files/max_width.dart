import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';
import 'file_rule_utils.dart';
import 'valtix_file_resolver.dart';

/// Validates that an image width is <= [max].
class MaxWidth extends Rule {
  final int max;
  const MaxWidth(this.max, {super.message});

  @override
  String get name => 'max_width';

  @override
  String get message =>
      'The :attribute field width must not be greater than :max.';

  @override
  bool get isAsync => true;

  @override
  Map<String, Object?> get parameters => {'max': max, 'max_width': max};

  @override
  Future<bool> validate(Object? value, {RuleContext? context}) async {
    if (value == null) return true;
    try {
      final file = await ValtixFileResolver.resolve(value);
      if (file == null) return false;
      final dims = await FileRuleUtils.readDimensions(file);
      if (dims == null) return false;
      return dims.width <= max;
    } catch (_) {
      return false;
    }
  }
}
