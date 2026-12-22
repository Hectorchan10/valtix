// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

part of 'annotations_test.dart';

// **************************************************************************
// ValtixGenerator
// **************************************************************************

class _$RegisterDataValtixAdapter extends ValtixAdapter<RegisterData> {
  const _$RegisterDataValtixAdapter();

  @override
  List<FieldValidation> fieldsOf(RegisterData model) {
    return <FieldValidation>[
      FieldValidation(
        name: 'name',
        value: model.name,
        rules: const <Rule>[Min(3), Max(50)],

        isRequired: true,
      ),
      FieldValidation(
        name: 'email',
        value: model.email,
        rules: const <Rule>[Email()],

        isRequired: true,
      ),
      FieldValidation(
        name: 'password',
        value: model.password,
        rules: const <Rule>[
          Min(8, message: 'La contraseña debe tener al menos :min caracteres.'),
        ],

        isRequired: true,
      ),
    ];
  }
}

const registerDataValtixAdapter = _$RegisterDataValtixAdapter();

extension RegisterDataValtixValidation on RegisterData {
  List<FieldValidation> get $valtixFields =>
      registerDataValtixAdapter.fieldsOf(this);

  Future<ValidationResult> validate({ValidationOptions? options}) {
    return Valtix.validateFields($valtixFields, options: options);
  }

  ValidationResult validateSync({ValidationOptions? options}) {
    return Valtix.validateFieldsSync($valtixFields, options: options);
  }
}
