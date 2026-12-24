import 'dart:convert';

/// A collection of validation messages keyed by rule name.
///
/// Used to provide locale translations loaded from JSON or defined in code.
class ValtixMessages {
  /// Rule name -> message template.
  final Map<String, String> messages;

  /// Optional locale identifier (e.g. `es`, `en`).
  final String? locale;

  /// Creates a [ValtixMessages] map.
  const ValtixMessages(this.messages, {this.locale});

  /// Creates messages from a JSON-decoded map.
  ///
  /// Non-string values are ignored.
  factory ValtixMessages.fromJson(Map<String, dynamic> json, {String? locale}) {
    final messages = <String, String>{};
    for (final entry in json.entries) {
      final value = entry.value;
      if (value is String) {
        messages[entry.key] = value;
      }
    }
    return ValtixMessages(messages, locale: locale);
  }

  /// Creates messages from a JSON string containing an object.
  ///
  /// Non-string values are ignored.
  factory ValtixMessages.fromJsonString(String json, {String? locale}) {
    final decoded = jsonDecode(json);
    if (decoded is! Map<String, dynamic>) {
      if (decoded is Map) {
        return ValtixMessages.fromJson(
          decoded.map((k, v) => MapEntry('$k', v)),
          locale: locale,
        );
      }
      throw const FormatException('Messages JSON must be an object.');
    }
    return ValtixMessages.fromJson(decoded, locale: locale);
  }

  /// Returns the template for [ruleName], or `null` if not found.
  String? operator [](String ruleName) => messages[ruleName];

  /// Whether a message exists for [ruleName].
  bool has(String ruleName) => messages.containsKey(ruleName);

  /// Returns a new [ValtixMessages] merging this with [other].
  ///
  /// Values from [other] override existing ones.
  ValtixMessages merge(ValtixMessages other) {
    return ValtixMessages({
      ...messages,
      ...other.messages,
    }, locale: other.locale ?? locale);
  }

  /// An empty message bundle.
  static const empty = ValtixMessages({});
}
