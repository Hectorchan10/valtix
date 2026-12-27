import 'dart:async';

import '../rule.dart';
import '../rule_context.dart';
import 'file_rule_utils.dart';
import 'valtix_file_resolver.dart';

/// Validates image aspect ratio (width / height).
///
/// [ratio] is the expected ratio (e.g. `16 / 9`).
/// [tolerance] allows small floating-point/encoding differences (default 0.01).
class AspectRatio extends Rule {
  final double ratio;
  final double tolerance;

  const AspectRatio(this.ratio, {this.tolerance = 0.01, super.message});

  @override
  String get name => 'aspect_ratio';

  @override
  String get message => 'The :attribute field aspect ratio is invalid.';

  @override
  bool get isAsync => true;

  @override
  Map<String, Object?> get parameters => {
    'ratio': ratio,
    'tolerance': tolerance,
  };

  @override
  Future<bool> validate(Object? value, {RuleContext? context}) async {
    if (value == null) return true;
    try {
      final file = await ValtixFileResolver.resolve(value);
      if (file == null) return false;
      final dims = await FileRuleUtils.readDimensions(file);
      if (dims == null) return false;
      if (dims.height == 0) return false;
      final actual = dims.width / dims.height;
      return (actual - ratio).abs() <= tolerance;
    } catch (_) {
      return false;
    }
  }
}
