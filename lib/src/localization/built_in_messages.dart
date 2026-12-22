import 'messages.dart';

/// Built-in locale message bundles shipped with Valtix.
///
/// Source of truth: JSON files in `assets/locales/` (fallback: `lib/src/localization/locales/`).
/// Regenerate with: `dart run valtix prepare`.
class ValtixBuiltInMessages {
  const ValtixBuiltInMessages._();

  static const en = ValtixMessages({
    'required': 'The :attribute field is required.',
    'present': 'The :attribute field must be present.',
    'nullable': 'The :attribute field may be null.',
    'filled': 'The :attribute field must not be empty when present.',
    'accepted': 'The :attribute field must be accepted.',
    'min': 'The :attribute field must be at least :min.',
    'max': 'The :attribute field must not be greater than :max.',
    'between': 'The :attribute field must be between :min and :max.',
    'email': 'The :attribute field must be a valid email address.',
    'url': 'The :attribute field must be a valid URL.',
    'alpha': 'The :attribute field must contain only letters.',
    'alpha_num': 'The :attribute field must contain only letters and numbers.',
    'alpha_dash': 'The :attribute field must contain only letters, numbers, dashes, and underscores.',
    'lowercase': 'The :attribute field must be lowercase.',
    'uppercase': 'The :attribute field must be uppercase.',
    'starts_with': 'The :attribute field must start with :prefix.',
    'ends_with': 'The :attribute field must end with :suffix.',
    'contains': 'The :attribute field must contain ":needle".',
    'regex': 'The :attribute field format is invalid.',
    'integer': 'The :attribute field must be an integer.',
    'numeric': 'The :attribute field must be numeric.',
    'multiple_of': 'The :attribute field must be a multiple of :factor.',
    'same': 'The :attribute field must match :other.',
    'different': 'The :attribute field must be different from :other.',
    'confirmed': 'The :attribute field confirmation does not match.',
    'in': 'The selected :attribute is invalid.',
    'not_in': 'The selected :attribute is invalid.',
    'date': 'The :attribute field must be a valid date.',
    'date_format': 'The :attribute field must match the format :format.',
    'uuid': 'The :attribute field must be a valid UUID.',
    'json': 'The :attribute field must be a valid JSON string.',
    'ip': 'The :attribute field must be a valid IP address.',
    'ipv4': 'The :attribute field must be a valid IPv4 address.',
    'ipv6': 'The :attribute field must be a valid IPv6 address.',
  }, locale: 'en');

  static const es = ValtixMessages({
    'required': 'El campo :attribute es obligatorio.',
    'present': 'El campo :attribute debe estar presente.',
    'nullable': 'El campo :attribute puede ser nulo.',
    'filled': 'El campo :attribute no debe estar vacío cuando esté presente.',
    'accepted': 'El campo :attribute debe ser aceptado.',
    'min': 'El campo :attribute debe tener al menos :min.',
    'max': 'El campo :attribute no puede ser mayor que :max.',
    'between': 'El campo :attribute debe estar entre :min y :max.',
    'email': 'El campo :attribute debe ser un correo electrónico válido.',
    'url': 'El campo :attribute debe ser una URL válida.',
    'alpha': 'El campo :attribute solo debe contener letras.',
    'alpha_num': 'El campo :attribute solo debe contener letras y números.',
    'alpha_dash': 'El campo :attribute solo debe contener letras, números, guiones y guiones bajos.',
    'lowercase': 'El campo :attribute debe estar en minúsculas.',
    'uppercase': 'El campo :attribute debe estar en mayúsculas.',
    'starts_with': 'El campo :attribute debe comenzar con :prefix.',
    'ends_with': 'El campo :attribute debe terminar con :suffix.',
    'contains': 'El campo :attribute debe contener ":needle".',
    'regex': 'El formato del campo :attribute no es válido.',
    'integer': 'El campo :attribute debe ser un número entero.',
    'numeric': 'El campo :attribute debe ser numérico.',
    'multiple_of': 'El campo :attribute debe ser múltiplo de :factor.',
    'same': 'El campo :attribute debe coincidir con :other.',
    'different': 'El campo :attribute debe ser diferente de :other.',
    'confirmed': 'La confirmación del campo :attribute no coincide.',
    'in': 'El campo :attribute seleccionado no es válido.',
    'not_in': 'El campo :attribute seleccionado no es válido.',
    'date': 'El campo :attribute debe ser una fecha válida.',
    'date_format': 'El campo :attribute debe coincidir con el formato :format.',
    'uuid': 'El campo :attribute debe ser un UUID válido.',
    'json': 'El campo :attribute debe ser una cadena JSON válida.',
    'ip': 'El campo :attribute debe ser una dirección IP válida.',
    'ipv4': 'El campo :attribute debe ser una dirección IPv4 válida.',
    'ipv6': 'El campo :attribute debe ser una dirección IPv6 válida.',
  }, locale: 'es');

  static final Map<String, ValtixMessages> locales = {'en': en, 'es': es};

  /// Returns built-in messages for [locale], or `null` if not bundled.
  static ValtixMessages? forLocale(String locale) => locales[locale];
}
