import 'field_validation.dart';

/// Interface implemented by generated Valtix model mixins.
///
/// This enables `Valtix.validate(model)` with no adapter parameter.
abstract interface class ValtixSchema {
  /// Validation fields for this model instance.
  List<FieldValidation> get $valtixFields;
}
