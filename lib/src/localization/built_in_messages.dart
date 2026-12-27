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
    'file': 'The :attribute field must be a valid file.',
    'image': 'The :attribute field must be a valid image.',
    'mimes': 'The :attribute field must be a file of type: :values.',
    'mimetypes': 'The :attribute field must be a file of type: :values.',
    'extensions':
        'The :attribute field must have one of these extensions: :values.',
    'max_file_size': 'The :attribute field must not be larger than :max MB.',
    'min_file_size': 'The :attribute field must be at least :min MB.',
    'image_dimensions': 'The :attribute field has invalid image dimensions.',
    'max_width': 'The :attribute field width must not be greater than :max.',
    'min_width': 'The :attribute field width must be at least :min.',
    'max_height': 'The :attribute field height must not be greater than :max.',
    'min_height': 'The :attribute field height must be at least :min.',
    'aspect_ratio': 'The :attribute field aspect ratio is invalid.',
  }, locale: 'en');

  static const es = ValtixMessages({
    'required': 'El campo :attribute es obligatorio.',
    'present': 'El campo :attribute debe estar presente.',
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
    'file': 'El campo :attribute debe ser un archivo válido.',
    'image': 'El campo :attribute debe ser una imagen válida.',
    'mimes': 'El formato del archivo :attribute no está permitido.',
    'mimetypes': 'El tipo de archivo :attribute no está permitido.',
    'extensions': 'La extensión del archivo :attribute no está permitida.',
    'max_file_size':
        'El archivo :attribute supera el tamaño máximo permitido de :max MB.',
    'min_file_size':
        'El archivo :attribute no alcanza el tamaño mínimo de :min MB.',
    'image_dimensions':
        'Las dimensiones de la imagen :attribute no son válidas.',
    'max_width': 'El ancho de la imagen :attribute supera el máximo permitido.',
    'min_width':
        'El ancho de la imagen :attribute es inferior al mínimo permitido.',
    'max_height':
        'La altura de la imagen :attribute supera el máximo permitido.',
    'min_height':
        'La altura de la imagen :attribute es inferior al mínimo permitido.',
    'aspect_ratio': 'La proporción de la imagen :attribute no es válida.',
  }, locale: 'es');

  static final Map<String, ValtixMessages> locales = {'en': en, 'es': es};

  /// Returns built-in messages for [locale], or `null` if not bundled.
  static ValtixMessages? forLocale(String locale) => locales[locale];
}
