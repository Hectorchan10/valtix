/// Options that control a single validation run.
///
/// These options apply only to the current validation call and never mutate
/// global [Valtix] configuration.
class ValidationOptions {
  /// Locale code to use for built-in messages (e.g. `en`, `es`).
  ///
  /// When null, the globally configured locale is used.
  final String? locale;

  /// When true, stops validating a field after its first failing rule.
  final bool stopOnFirstError;

  /// If provided, only these field names are validated.
  final List<String>? only;

  /// Field names to skip during validation.
  final List<String>? except;

  const ValidationOptions({
    this.locale,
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
    String? locale,
    bool? stopOnFirstError,
    List<String>? only,
    List<String>? except,
  }) {
    return ValidationOptions(
      locale: locale ?? this.locale,
      stopOnFirstError: stopOnFirstError ?? this.stopOnFirstError,
      only: only ?? this.only,
      except: except ?? this.except,
    );
  }
}
