import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';
import 'file_rule_utils.dart';
import 'valtix_file_resolver.dart';

/// Validates that an image height is <= [max].
class MaxHeight extends Rule {
  final int max;
  const MaxHeight(this.max, {super.message});

  @override
  String get name => 'max_height';

  @override
  String get message =>
      'The :attribute field height must not be greater than :max.';

  @override
  bool get isAsync => true;

  @override
  Map<String, Object?> get parameters => {'max': max, 'max_height': max};

  @override
  Future<bool> validate(Object? value, {RuleContext? context}) async {
    if (value == null) return true;
    try {
      final file = await ValtixFileResolver.resolve(value);
      if (file == null) return false;
      final dims = await FileRuleUtils.readDimensions(file);
      if (dims == null) return false;
      return dims.height <= max;
    } catch (_) {
      return false;
    }
  }
}
