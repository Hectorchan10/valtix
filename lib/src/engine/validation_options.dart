/// Options that control a single validation run.
///
/// These options apply only to the current validation call and never mutate
/// global [Valtix] configuration.
class ValidationOptions {
  /// When true, stops validation at the first failing rule.
  ///
  /// No further rules or fields are evaluated after the first failure.
  final bool stopOnFirstError;

  /// If provided, only these field names are validated.
  final List<String>? only;

  /// Field names to skip during validation.
  final List<String>? except;

  /// Creates [ValidationOptions].
  const ValidationOptions({
    this.stopOnFirstError = false,
    this.only,
    this.except,
  });

  /// Returns whether [fieldName] should be validated under these options.
  ///
  /// Rules:
  /// - if [only] is provided, the field must be in [only].
  /// - if [except] is provided, the field must not be in [except].
  /// - if both are provided, both conditions apply ([only] narrows, [except]
  ///   excludes).
  bool shouldValidateField(String fieldName) {
    final only = this.only;
    if (only != null && !only.contains(fieldName)) return false;
    final except = this.except;
    if (except != null && except.contains(fieldName)) return false;
    return true;
  }

  /// Returns a copy with the given values replaced.
  ValidationOptions copyWith({
    bool? stopOnFirstError,
    List<String>? only,
    List<String>? except,
  }) {
    return ValidationOptions(
      stopOnFirstError: stopOnFirstError ?? this.stopOnFirstError,
      only: only ?? this.only,
      except: except ?? this.except,
    );
  }

  @override
  String toString() =>
      'ValidationOptions(stopOnFirstError: $stopOnFirstError, only: $only, except: $except)';
}
