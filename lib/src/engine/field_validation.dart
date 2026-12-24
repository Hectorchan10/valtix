import '../rules/presence/required.dart';
import '../rules/rule.dart';

/// Describes a single field to validate.
///
/// This is the engine input. It can be built manually or produced by generated
/// adapters in later phases.
class FieldValidation {
  /// Field/attribute name.
  final String name;

  /// The value to validate.
  final Object? value;

  /// Rules to apply.
  final List<Rule> rules;

  /// Custom messages for this field keyed by rule name.
  final Map<String, String> messages;

  /// Whether the field is present in the source data.
  ///
  /// Important for [Present] and [Filled] rules. Defaults to `true`.
  final bool isPresent;

  /// Optional display name used in messages as `:attribute`.
  ///
  /// When null, [name] is used.
  final String? label;

  /// Whether this field was declared required by the model/constructor.
  ///
  /// When true, a [Required] rule is automatically enforced (without
  /// duplicating it if already present).
  final bool isRequired;

  /// Creates a [FieldValidation].
  const FieldValidation({
    required this.name,
    required this.value,
    required this.rules,
    this.messages = const {},
    this.isPresent = true,
    this.label,
    this.isRequired = false,
  });

  /// The name used in error messages.
  String get attribute => label ?? name;

  /// Returns the effective rules, including auto-required when applicable.
  List<Rule> effectiveRules() {
    if (!isRequired) return rules;
    final hasRequired = rules.any((r) => r.name == 'required');
    if (hasRequired) return rules;
    return [const Required(), ...rules];
  }
}
