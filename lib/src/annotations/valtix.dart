import 'dart:convert';

import '../engine/field_validation.dart';
import '../engine/validation_engine.dart';
import '../engine/valtix_adapter.dart';
import '../engine/valtix_schema.dart';
import '../engine/validation_options.dart';
import '../localization/built_in_messages.dart';
import '../localization/message_resolver.dart';
import '../localization/messages.dart';
import '../localization/messages_loader.dart';
import '../registry/rule_registry.dart';
import '../results/validation_result.dart';
import '../rules/rule.dart';

/// Marks a class as a Valtix-validated model and provides the main API.
///
/// Use as annotation:
/// ```dart
/// @Valtix()
/// class UserDto { ... }
/// ```
class Valtix {
  /// Optional model-level locale hint.
  final String? locale;

  /// Creates a [Valtix] annotation/configuration.
  const Valtix({this.locale});

  static final RuleRegistry _registry = RuleRegistry();

  /// Global rule registry for custom rules.
  static RuleRegistry get registry => _registry;

  /// Registers a custom rule instance.
  static void register(Rule rule) => _registry.register(rule);

  /// Registers multiple custom rule instances.
  static void registerAll(Iterable<Rule> rules) => _registry.registerAll(rules);

  static ValtixMessages _messages = ValtixBuiltInMessages.en;
  static Map<String, String> _globalMessages = const {};
  static String? _locale = 'en';
  static ValidationOptions _defaultOptions = const ValidationOptions();

  /// Configured locale messages used as default translations.
  static ValtixMessages get messages => _messages;

  /// Global custom messages keyed by rule name.
  static Map<String, String> get globalMessages => _globalMessages;

  /// Currently configured locale (informational / selection hint).
  static String? get localeName => _locale;

  /// Default validation options used when a call does not specify them.
  static ValidationOptions get defaultOptions => _defaultOptions;

  /// Configures default messages and options used by validation.
  ///
  /// If [locale] is provided and [messages] is omitted, Valtix will use
  /// built-in messages for that locale when available (`en`, `es`).
  ///
  /// [messagesJson] loads a custom locale messages bundle from a JSON string
  /// (object of `ruleName: message`). Works on all platforms (including web).
  ///
  /// [messagesPath] loads the same JSON from a file path (Dart/Flutter IO only;
  /// not supported on web). Optional and intended for custom languages.
  ///
  /// For custom locale bundles, the JSON must define all built-in message keys.
  ///
  /// [options] sets default validation options (e.g. `stopOnFirstError`).
  /// Per-call options override these defaults.
  static void configure({
    ValtixMessages? messages,
    String? messagesJson,
    String? messagesPath,
    Map<String, String>? globalMessages,
    String? locale,
    ValidationOptions? options,
  }) {
    if (locale != null) {
      _locale = locale;
    }

    ValtixMessages? resolvedMessages = messages;
    if (resolvedMessages == null && messagesJson != null) {
      resolvedMessages = _loadMessagesFromJson(
        messagesJson,
        locale: locale,
        source: 'messagesJson',
      );
    } else if (resolvedMessages == null && messagesPath != null) {
      final content = readMessagesFile(messagesPath);
      resolvedMessages = _loadMessagesFromJson(
        content,
        locale: locale,
        source: messagesPath,
      );
    } else if (resolvedMessages == null && locale != null) {
      final builtIn = ValtixBuiltInMessages.forLocale(locale);
      if (builtIn != null) {
        resolvedMessages = builtIn;
      }
    }

    if (resolvedMessages != null) {
      _messages = resolvedMessages;
    }
    if (globalMessages != null) {
      _globalMessages = Map.unmodifiable(globalMessages);
    }
    if (options != null) {
      _defaultOptions = options;
    }
  }

  static ValtixMessages _loadMessagesFromJson(
    String content, {
    String? locale,
    required String source,
  }) {
    final decoded = jsonDecode(content);
    if (decoded is! Map) {
      throw FormatException(
        'Messages JSON must be an object (source: $source).',
      );
    }

    final messages = <String, String>{};
    for (final entry in decoded.entries) {
      final value = entry.value;
      if (value is String) {
        messages['${entry.key}'] = value;
      }
    }

    final requiredKeys = ValtixBuiltInMessages.en.messages.keys.toSet();
    final missing = requiredKeys.difference(messages.keys.toSet()).toList()
      ..sort();
    if (missing.isNotEmpty) {
      throw FormatException(
        'Messages JSON is missing required keys: ${missing.join(', ')} (source: $source).',
      );
    }

    return ValtixMessages(messages, locale: locale);
  }

  /// Resets global message/option configuration to defaults.
  ///
  /// This also resets default [ValidationOptions].
  static void resetMessages() {
    _messages = ValtixBuiltInMessages.en;
    _globalMessages = const {};
    _locale = 'en';
    _defaultOptions = const ValidationOptions();
  }

  /// Creates a [MessageResolver] using current global configuration.
  static MessageResolver createMessageResolver({
    ValtixMessages? localeMessages,
    Map<String, String>? globalMessages,
  }) {
    return MessageResolver(
      localeMessages: localeMessages ?? _messages,
      globalMessages: globalMessages ?? _globalMessages,
    );
  }

  static const ValidationEngine _engine = ValidationEngine();

  static final Map<Type, ValtixAdapter<dynamic>> _adapters = {};

  /// Registers an adapter for type [T].
  ///
  /// Generated code or application bootstrap can call this. Generated
  /// extensions also allow validation without registry lookup.
  static void registerAdapter<T>(ValtixAdapter<T> adapter) {
    _adapters[T] = adapter;
  }

  /// Returns the registered adapter for [T], or `null`.
  static ValtixAdapter<T>? adapterFor<T>() {
    final adapter = _adapters[T];
    if (adapter is ValtixAdapter<T>) return adapter;
    return null;
  }

  /// Removes all registered adapters (useful in tests).
  static void resetAdapters() {
    _adapters.clear();
  }

  /// Removes all registered custom rules.
  static void resetRegistry() {
    _registry.clear();
  }

  /// Resets global configuration, adapters, and custom rule registry.
  static void reset() {
    resetMessages();
    resetAdapters();
    resetRegistry();
  }

  /// Validates a model using a generated schema or registered/explicit adapter.
  ///
  /// For generated models, prefer the extension: `await model.validate()`.
  static Future<ValidationResult> validate<T>(
    T model, {
    ValtixAdapter<T>? adapter,
    ValidationOptions? options,
    ValtixMessages? localeMessages,
    Map<String, String>? globalMessages,
    MessageResolver? resolver,
  }) {
    final fields = _fieldsOf(model, adapter: adapter);
    return validateFields(
      fields,
      options: options,
      localeMessages: localeMessages,
      globalMessages: globalMessages,
      resolver: resolver,
    );
  }

  /// Synchronously validates a model using a generated schema or adapter.
  static ValidationResult validateSync<T>(
    T model, {
    ValtixAdapter<T>? adapter,
    ValidationOptions? options,
    ValtixMessages? localeMessages,
    Map<String, String>? globalMessages,
    MessageResolver? resolver,
  }) {
    final fields = _fieldsOf(model, adapter: adapter);
    return validateFieldsSync(
      fields,
      options: options,
      localeMessages: localeMessages,
      globalMessages: globalMessages,
      resolver: resolver,
    );
  }

  /// Validates a set of fields asynchronously.
  static Future<ValidationResult> validateFields(
    List<FieldValidation> fields, {
    ValidationOptions? options,
    ValtixMessages? localeMessages,
    Map<String, String>? globalMessages,
    MessageResolver? resolver,
  }) {
    final effectiveOptions = _resolveOptions(options);
    return _engine.validate(
      fields,
      resolver:
          resolver ??
          _resolverFor(
            localeMessages: localeMessages,
            globalMessages: globalMessages,
          ),
      options: effectiveOptions,
    );
  }

  /// Validates a set of fields synchronously.
  static ValidationResult validateFieldsSync(
    List<FieldValidation> fields, {
    ValidationOptions? options,
    ValtixMessages? localeMessages,
    Map<String, String>? globalMessages,
    MessageResolver? resolver,
  }) {
    final effectiveOptions = _resolveOptions(options);
    return _engine.validateSync(
      fields,
      resolver:
          resolver ??
          _resolverFor(
            localeMessages: localeMessages,
            globalMessages: globalMessages,
          ),
      options: effectiveOptions,
    );
  }

  static List<FieldValidation> _fieldsOf<T>(
    T model, {
    ValtixAdapter<T>? adapter,
  }) {
    if (model is ValtixSchema) {
      return (model as ValtixSchema).$valtixFields;
    }
    final resolved = adapter ?? adapterFor<T>() ?? _adapters[model.runtimeType];
    if (resolved == null) {
      throw StateError(
        'No ValtixAdapter registered for type $T. '
        'Use the generated extension (model.validate()), '
        'pass adapter: ..., or call Valtix.registerAdapter<$T>(...).',
      );
    }
    return resolved.fieldsOf(model);
  }

  static ValidationOptions _resolveOptions(ValidationOptions? options) {
    // Per-call options take precedence over global defaults.
    return options ?? _defaultOptions;
  }

  static MessageResolver _resolverFor({
    ValtixMessages? localeMessages,
    Map<String, String>? globalMessages,
  }) {
    return MessageResolver(
      localeMessages: localeMessages ?? _messages,
      globalMessages: globalMessages ?? _globalMessages,
    );
  }
}
