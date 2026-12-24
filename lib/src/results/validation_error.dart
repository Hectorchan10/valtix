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

  /// Creates a [ValidationError].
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

  @override
  bool operator ==(Object other) {
    return other is ValidationError &&
        other.attribute == attribute &&
        other.rule == rule &&
        other.message == message &&
        other.value == value &&
        _mapEquals(other.parameters, parameters);
  }

  @override
  int get hashCode => Object.hash(
    attribute,
    rule,
    message,
    value,
    Object.hashAllUnordered(
      parameters.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );

  static bool _mapEquals(Map<String, Object?> a, Map<String, Object?> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (!b.containsKey(entry.key) || b[entry.key] != entry.value) {
        return false;
      }
    }
    return true;
  }
}
