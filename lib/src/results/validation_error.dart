/// A single validation failure for a specific field and rule.
class ValidationError {
  /// The field/attribute that failed validation.
  final String attribute;

  /// The rule name that produced this error (e.g. `required`, `min`).
  final String rule;

  /// The resolved, human-readable error message.
  final String message;

  /// The value that failed validation.
  final Object? value;

  /// Parameters associated with the rule/message (e.g. `min`, `max`, `other`).
  final Map<String, Object?> parameters;

  const ValidationError({
    required this.attribute,
    required this.rule,
    required this.message,
    required this.value,
    this.parameters = const {},
  });

  @override
  String toString() =>
      'ValidationError(attribute: $attribute, rule: $rule, message: $message)';
}
