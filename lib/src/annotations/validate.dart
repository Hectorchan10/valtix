import '../rules/rule.dart';

/// Declares validation rules for a model property.
///
/// Example:
/// ```dart
/// @Validate([Min(3), Max(10, message: 'Too long')], label: 'Name')
/// final String name;
/// ```
class Validate {
  /// Rules applied to the annotated property.
  final List<Rule> rules;

  /// Optional human-friendly attribute name for error messages.
  final String? label;

  /// Creates a [Validate] annotation.
  const Validate(this.rules, {this.label});
}
