/// Context passed to rules during validation.
///
/// Provides access to the field being validated and the full data map so rules
/// like [Same], [Different], and [Confirmed] can compare against other fields.
class RuleContext {
  /// The name of the attribute currently being validated.
  final String attribute;

  /// The full set of field values available for cross-field validation.
  final Map<String, Object?> data;

  /// Creates a [RuleContext].
  const RuleContext({required this.attribute, this.data = const {}});

  /// Returns the value of another field, or `null` if it is not present.
  Object? valueOf(String field) => data[field];

  /// Returns whether another field exists in [data].
  bool hasField(String field) => data.containsKey(field);
}
