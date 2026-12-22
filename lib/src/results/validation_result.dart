import 'validation_error.dart';

/// Result of validating a model or field set.
class ValidationResult {
  final Map<String, List<ValidationError>> _errors;

  /// Creates a result from a map of field errors.
  ValidationResult(Map<String, List<ValidationError>> errors)
    : _errors = {
        for (final entry in errors.entries)
          entry.key: List.unmodifiable(entry.value),
      };

  /// Creates a successful result with no errors.
  const ValidationResult.success() : _errors = const {};

  /// Whether validation passed with no errors.
  bool get isValid => _errors.isEmpty;

  /// Whether validation failed.
  bool get isNotValid => _errors.isNotEmpty;

  /// Alias for [isNotValid].
  bool get hasErrors => isNotValid;

  /// All errors grouped by field name.
  Map<String, List<String>> get errors => {
    for (final entry in _errors.entries)
      entry.key: entry.value.map((e) => e.message).toList(),
  };

  /// All structured errors grouped by field name.
  Map<String, List<ValidationError>> get errorDetails =>
      Map.unmodifiable(_errors);

  /// Flat list of all errors in order.
  List<ValidationError> get allErrors =>
      _errors.values.expand((e) => e).toList(growable: false);

  /// Total number of validation errors.
  int get errorCount => allErrors.length;

  /// Names of rules that failed (unique, in order of appearance).
  List<String> get failedRules {
    final seen = <String>{};
    final out = <String>[];
    for (final error in allErrors) {
      if (seen.add(error.rule)) out.add(error.rule);
    }
    return List.unmodifiable(out);
  }

  /// The first error message, or `null` when valid.
  String? get firstError {
    for (final entry in _errors.entries) {
      if (entry.value.isNotEmpty) return entry.value.first.message;
    }
    return null;
  }

  /// The first structured error, or `null` when valid.
  ValidationError? get firstErrorDetail {
    for (final entry in _errors.entries) {
      if (entry.value.isNotEmpty) return entry.value.first;
    }
    return null;
  }

  /// Whether [field] has any validation error.
  bool hasError(String field) => _errors[field]?.isNotEmpty ?? false;

  /// Error messages for [field]. Returns an empty list when none.
  List<String> errorsFor(String field) =>
      _errors[field]?.map((e) => e.message).toList() ?? const [];

  /// The first error message for [field], or `null`.
  String? firstErrorFor(String field) => _errors[field]?.firstOrNull?.message;

  /// Structured errors for [field]. Returns an empty list when none.
  List<ValidationError> errorDetailsFor(String field) =>
      _errors[field] ?? const [];

  @override
  String toString() =>
      isValid ? 'ValidationResult(valid)' : 'ValidationResult(errors: $errors)';
}
