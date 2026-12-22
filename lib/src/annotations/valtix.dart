import '../engine/field_validation.dart';
import '../engine/validation_engine.dart';
import '../engine/valtix_adapter.dart';
import '../engine/valtix_schema.dart';
import '../engine/validation_options.dart';
import '../localization/built_in_messages.dart';
import '../localization/message_resolver.dart';
import '../localization/messages.dart';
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
  /// [options] sets default validation options (e.g. `stopOnFirstError`).
  /// Per-call options override these defaults.
  static void configure({
    ValtixMessages? messages,
    Map<String, String>? globalMessages,
    String? locale,
    ValidationOptions? options,
  }) {
    if (locale != null) {
      _locale = locale;
    }
    if (messages != null) {
      _messages = messages;
    } else if (locale != null) {
      final builtIn = ValtixBuiltInMessages.forLocale(locale);
      if (builtIn != null) {
        _messages = builtIn;
      }
    }
    if (globalMessages != null) {
      _globalMessages = Map.unmodifiable(globalMessages);
    }
    if (options != null) {
      _defaultOptions = options;
    }
  }

  /// Resets global message/option configuration to defaults.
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
            options: effectiveOptions,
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
            options: effectiveOptions,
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
    final resolved = adapter ?? adapterFor<T>();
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
    required ValidationOptions options,
    ValtixMessages? localeMessages,
    Map<String, String>? globalMessages,
  }) {
    final resolvedLocaleMessages =
        localeMessages ?? _messagesForLocale(options.locale) ?? _messages;
    return MessageResolver(
      localeMessages: resolvedLocaleMessages,
      globalMessages: globalMessages ?? _globalMessages,
    );
  }

  static ValtixMessages? _messagesForLocale(String? locale) {
    if (locale == null) return null;
    return ValtixBuiltInMessages.forLocale(locale);
  }
}
