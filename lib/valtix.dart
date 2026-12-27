/// Valtix — typed validation for Dart.
///
/// Provides:
/// - declarative validation with annotations (`@Valtix`, `@Validate`)
/// - a rule engine (sync/async rules, custom rules, cross-field context)
/// - generated extensions for `model.validate()` / `model.validateSync()`
/// - localizable messages and per-call validation options
library;

export 'src/annotations/valtix.dart';
export 'src/annotations/validate.dart';
export 'src/rules/rule.dart';
export 'src/rules/rule_context.dart';
export 'src/registry/rule_registry.dart';
export 'src/localization/messages.dart';
export 'src/localization/message_resolver.dart';
export 'src/localization/built_in_messages.dart';
export 'src/results/validation_error.dart';
export 'src/results/validation_result.dart';
export 'src/engine/field_validation.dart';
export 'src/engine/validation_engine.dart';
export 'src/engine/validation_options.dart';
export 'src/engine/valtix_adapter.dart';
export 'src/engine/valtix_schema.dart';

// Presence rules
export 'src/rules/presence/required.dart';
export 'src/rules/presence/present.dart';
export 'src/rules/presence/filled.dart';
export 'src/rules/presence/accepted.dart';

// Size / string / numeric rules
export 'src/rules/numbers/min.dart';
export 'src/rules/numbers/max.dart';
export 'src/rules/numbers/between.dart';
export 'src/rules/strings/email.dart';
export 'src/rules/strings/url.dart';
export 'src/rules/strings/alpha.dart';
export 'src/rules/strings/alpha_num.dart';
export 'src/rules/strings/alpha_dash.dart';
export 'src/rules/strings/lowercase.dart';
export 'src/rules/strings/uppercase.dart';
export 'src/rules/strings/starts_with.dart';
export 'src/rules/strings/ends_with.dart';
export 'src/rules/strings/contains.dart';
export 'src/rules/strings/regex.dart';

// Numeric rules
export 'src/rules/numbers/integer.dart';
export 'src/rules/numbers/numeric.dart';
export 'src/rules/numbers/multiple_of.dart';

// Comparison rules
export 'src/rules/comparisons/same.dart';
export 'src/rules/comparisons/different.dart';
export 'src/rules/comparisons/confirmed.dart';
export 'src/rules/comparisons/in_list.dart';
export 'src/rules/comparisons/not_in.dart';

// Format rules
export 'src/rules/formats/date.dart';
export 'src/rules/formats/date_format.dart';
export 'src/rules/formats/uuid.dart';
export 'src/rules/formats/json.dart';
export 'src/rules/formats/ip.dart';

// File / image rules
export 'src/rules/files/valtix_file.dart';
export 'src/rules/files/memory_valtix_file.dart';
export 'src/rules/files/valtix_file_resolver.dart';
export 'src/rules/files/io_valtix_file.dart';
export 'src/rules/files/file.dart';
export 'src/rules/files/image.dart';
export 'src/rules/files/mimes.dart';
export 'src/rules/files/mimetypes.dart';
export 'src/rules/files/extensions.dart';
export 'src/rules/files/max_file_size.dart';
export 'src/rules/files/min_file_size.dart';
export 'src/rules/files/image_dimensions.dart';
export 'src/rules/files/max_width.dart';
export 'src/rules/files/min_width.dart';
export 'src/rules/files/max_height.dart';
export 'src/rules/files/min_height.dart';
export 'src/rules/files/aspect_ratio.dart';
