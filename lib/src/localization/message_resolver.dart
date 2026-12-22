import '../rules/rule.dart';
import 'messages.dart';

/// Resolves the final validation message for a failed rule.
///
/// Priority (highest to lowest):
/// 1. Field-level custom message for the specific rule.
/// 2. Rule instance custom message (`Min(8, message: '...')`).
/// 3. Global custom message for the rule (`Valtix.configure(globalMessages: ...)`).
/// 4. Locale translation from [localeMessages].
/// 5. Rule default message ([Rule.message]).
class MessageResolver {
  /// Translations for the selected locale.
  final ValtixMessages localeMessages;

  /// Global custom messages keyed by rule name.
  final Map<String, String> globalMessages;

  const MessageResolver({
    this.localeMessages = ValtixMessages.empty,
    this.globalMessages = const {},
  });

  /// Resolves a message for a failed [rule] on [attribute].
  ///
  /// [fieldMessages] are custom messages for the specific field/rule.
  ///
  /// [value] is the failing value; it is exposed as `:value`.
  /// [extraParameters] can provide additional interpolation values such as
  /// `:attribute` overrides or context-derived values.
  String resolve({
    required String attribute,
    required Rule rule,
    Object? value,
    Map<String, String>? fieldMessages,
    Map<String, Object?> extraParameters = const {},
  }) {
    final template = _selectTemplate(rule, fieldMessages);
    final parameters = <String, Object?>{
      ...rule.parameters,
      ...extraParameters,
      'attribute': attribute,
      'value': value,
    };
    return interpolate(template, parameters);
  }

  String _selectTemplate(Rule rule, Map<String, String>? fieldMessages) {
    final fieldMessage = fieldMessages?[rule.name];
    if (fieldMessage != null) return fieldMessage;

    final ruleMessage = rule.customMessage;
    if (ruleMessage != null) return ruleMessage;

    final globalMessage = globalMessages[rule.name];
    if (globalMessage != null) return globalMessage;

    final localeMessage = localeMessages[rule.name];
    if (localeMessage != null) return localeMessage;

    return rule.message;
  }

  /// Replaces `:key` placeholders in [template] with parameter values.
  ///
  /// Unknown placeholders are left intact.
  static String interpolate(String template, Map<String, Object?> parameters) {
    return template.replaceAllMapped(RegExp(r':([a-zA-Z_][a-zA-Z0-9_]*)'), (
      match,
    ) {
      final key = match.group(1)!;
      if (!parameters.containsKey(key)) return match.group(0)!;
      final value = parameters[key];
      return value?.toString() ?? 'null';
    });
  }
}
