import 'field_validation.dart';

/// Adapter that exposes a model's validation fields to the Valtix engine.
///
/// Generated code implements this interface for annotated models.
abstract class ValtixAdapter<T> {
  /// Creates a [ValtixAdapter].
  const ValtixAdapter();

  /// Returns the field validations for [model].
  List<FieldValidation> fieldsOf(T model);
}
