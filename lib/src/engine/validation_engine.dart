import 'dart:async';

import '../localization/message_resolver.dart';
import '../localization/messages.dart';
import '../results/validation_error.dart';
import '../results/validation_result.dart';
import '../rules/rule.dart';
import '../rules/rule_context.dart';
import 'field_validation.dart';
import 'validation_options.dart';

/// Executes validation rules for a set of fields.
///
/// This engine is independent from rule implementations and from code
/// generation. Adapters/annotations can build [FieldValidation] inputs.
class ValidationEngine {
  /// Creates a [ValidationEngine].
  const ValidationEngine();

  /// Validates [fields] asynchronously.
  ///
  /// Supports both sync and async rules.
  Future<ValidationResult> validate(
    List<FieldValidation> fields, {
    ValtixMessages localeMessages = ValtixMessages.empty,
    Map<String, String> globalMessages = const {},
    MessageResolver? resolver,
    ValidationOptions options = const ValidationOptions(),
  }) async {
    final messageResolver =
        resolver ??
        MessageResolver(
          localeMessages: localeMessages,
          globalMessages: globalMessages,
        );
    final activeFields = _selectFields(fields, options);
    final data = _buildDataMap(fields); // context sees all provided fields
    final errors = <String, List<ValidationError>>{};

    for (final field in activeFields) {
      final context = RuleContext(attribute: field.name, data: data);
      final fieldErrors = <ValidationError>[];
      final rules = field.effectiveRules();
      final isNullable = _hasNullableRule(rules);

      for (final rule in rules) {
        if (_shouldSkipRule(
          value: field.value,
          isNullable: isNullable,
          rule: rule,
        )) {
          continue;
        }

        final passed = await rule.validate(field.value, context: context);
        if (passed == true) continue;

        fieldErrors.add(
          _buildError(
            field: field,
            rule: rule,
            messageResolver: messageResolver,
          ),
        );
        if (options.stopOnFirstError) {
          errors[field.name] = fieldErrors;
          return ValidationResult(errors);
        }
      }

      if (fieldErrors.isNotEmpty) {
        errors[field.name] = fieldErrors;
      }
    }

    return ValidationResult(errors);
  }

  /// Validates [fields] synchronously.
  ///
  /// Throws [StateError] if any rule returns a [Future].
  ValidationResult validateSync(
    List<FieldValidation> fields, {
    ValtixMessages localeMessages = ValtixMessages.empty,
    Map<String, String> globalMessages = const {},
    MessageResolver? resolver,
    ValidationOptions options = const ValidationOptions(),
  }) {
    final messageResolver =
        resolver ??
        MessageResolver(
          localeMessages: localeMessages,
          globalMessages: globalMessages,
        );
    final activeFields = _selectFields(fields, options);
    final data = _buildDataMap(fields);
    final errors = <String, List<ValidationError>>{};

    for (final field in activeFields) {
      final context = RuleContext(attribute: field.name, data: data);
      final fieldErrors = <ValidationError>[];
      final rules = field.effectiveRules();
      final isNullable = _hasNullableRule(rules);

      for (final rule in rules) {
        if (_shouldSkipRule(
          value: field.value,
          isNullable: isNullable,
          rule: rule,
        )) {
          continue;
        }

        final result = rule.validate(field.value, context: context);
        if (result is Future<bool>) {
          throw StateError(
            'Rule "${rule.name}" on field "${field.name}" returned a Future. '
            'Use validate()/validateFields() for async rules.',
          );
        }
        if (result) continue;

        fieldErrors.add(
          _buildError(
            field: field,
            rule: rule,
            messageResolver: messageResolver,
          ),
        );
        if (options.stopOnFirstError) {
          errors[field.name] = fieldErrors;
          return ValidationResult(errors);
        }
      }

      if (fieldErrors.isNotEmpty) {
        errors[field.name] = fieldErrors;
      }
    }

    return ValidationResult(errors);
  }

  List<FieldValidation> _selectFields(
    List<FieldValidation> fields,
    ValidationOptions options,
  ) {
    if (options.only == null && options.except == null) return fields;
    return fields
        .where((f) => options.shouldValidateField(f.name))
        .toList(growable: false);
  }

  Map<String, Object?> _buildDataMap(List<FieldValidation> fields) {
    final data = <String, Object?>{};
    for (final field in fields) {
      if (field.isPresent) {
        data[field.name] = field.value;
      }
    }
    return data;
  }

  bool _hasNullableRule(List<Rule> rules) {
    for (final rule in rules) {
      if (rule.name == 'nullable') return true;
    }
    return false;
  }

  bool _shouldSkipRule({
    required Object? value,
    required bool isNullable,
    required Rule rule,
  }) {
    if (value == null && isNullable && rule.name != 'nullable') return true;
    if (value == null && !rule.validatesNull) return true;
    return false;
  }

  ValidationError _buildError({
    required FieldValidation field,
    required Rule rule,
    required MessageResolver messageResolver,
  }) {
    final message = messageResolver.resolve(
      attribute: field.attribute,
      rule: rule,
      value: field.value,
      fieldMessages: field.messages,
    );
    return ValidationError(
      attribute: field.name,
      rule: rule.name,
      message: message,
      value: field.value,
      parameters: rule.parameters,
    );
  }
}
