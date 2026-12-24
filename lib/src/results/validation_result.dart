import 'validation_error.dart';

/// Result of validating a model or field set.
class ValidationResult {
  final Map<String, List<ValidationError>> _errors;
  final Map<String, List<String>> _errorMessages;
  final List<ValidationError> _allErrors;
  final List<String> _failedRules;

  /// Creates a result from a map of field errors.
  ValidationResult(Map<String, List<ValidationError>> errors)
    : _errors = Map<String, List<ValidationError>>.unmodifiable({
        for (final entry in errors.entries)
          entry.key: List<ValidationError>.unmodifiable(entry.value),
      }),
      _errorMessages = Map<String, List<String>>.unmodifiable({
        for (final entry in errors.entries)
          entry.key: List<String>.unmodifiable(
            entry.value.map((e) => e.message),
          ),
      }),
      _allErrors = List<ValidationError>.unmodifiable(
        errors.values.expand((e) => e),
      ),
      _failedRules = _computeFailedRules(errors);

  /// Creates a successful result with no errors.
  const ValidationResult.success()
    : _errors = const {},
      _errorMessages = const {},
      _allErrors = const [],
      _failedRules = const [];

  static List<String> _computeFailedRules(
    Map<String, List<ValidationError>> errors,
  ) {
    final seen = <String>{};
    final out = <String>[];
    for (final fieldErrors in errors.values) {
      for (final error in fieldErrors) {
        if (seen.add(error.rule)) out.add(error.rule);
      }
    }
    return List.unmodifiable(out);
  }

  /// Whether validation passed with no errors.
  bool get isValid => _errors.isEmpty;

  /// Whether validation failed.
  bool get isNotValid => _errors.isNotEmpty;

  /// Alias for [isNotValid].
  bool get hasErrors => isNotValid;

  /// All errors grouped by field name.
  Map<String, List<String>> get errors => _errorMessages;

  /// All structured errors grouped by field name.
  Map<String, List<ValidationError>> get errorDetails => _errors;

  /// Flat list of all errors in order.
  List<ValidationError> get allErrors => _allErrors;

  /// Total number of validation errors.
  int get errorCount => _allErrors.length;

  /// Names of rules that failed (unique, in order of appearance).
  List<String> get failedRules => _failedRules;

  /// The first error message, or `null` when valid.
  String? get firstError =>
      _allErrors.isEmpty ? null : _allErrors.first.message;

  /// The first structured error, or `null` when valid.
  ValidationError? get firstErrorDetail =>
      _allErrors.isEmpty ? null : _allErrors.first;

  /// Whether [field] has any validation error.
  bool hasError(String field) => _errors[field]?.isNotEmpty ?? false;

  /// Error messages for [field]. Returns an empty list when none.
  List<String> errorsFor(String field) => _errorMessages[field] ?? const [];

  /// The first error message for [field], or `null`.
  String? firstErrorFor(String field) => _errors[field]?.firstOrNull?.message;

  /// Structured errors for [field]. Returns an empty list when none.
  List<ValidationError> errorDetailsFor(String field) =>
      _errors[field] ?? const [];

  @override
  String toString() =>
      isValid ? 'ValidationResult(valid)' : 'ValidationResult(errors: $errors)';
}
