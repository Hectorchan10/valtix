// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

part of 'validation_options_test.dart';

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
        rules: const <Rule>[Min(8), StrongPassword()],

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

class _$ProfileDataValtixAdapter extends ValtixAdapter<ProfileData> {
  const _$ProfileDataValtixAdapter();

  @override
  List<FieldValidation> fieldsOf(ProfileData model) {
    return <FieldValidation>[
      FieldValidation(
        name: 'username',
        value: model.username,
        rules: const <Rule>[Required(), Min(2)],

        isRequired: false,
      ),
      FieldValidation(
        name: 'email',
        value: model.email,
        rules: const <Rule>[Email()],

        isRequired: false,
      ),
      FieldValidation(
        name: 'emailConfirmation',
        value: model.emailConfirmation,
        rules: const <Rule>[Same('email')],

        isRequired: false,
      ),
    ];
  }
}

const profileDataValtixAdapter = _$ProfileDataValtixAdapter();

extension ProfileDataValtixValidation on ProfileData {
  List<FieldValidation> get $valtixFields =>
      profileDataValtixAdapter.fieldsOf(this);

  Future<ValidationResult> validate({ValidationOptions? options}) {
    return Valtix.validateFields($valtixFields, options: options);
  }

  ValidationResult validateSync({ValidationOptions? options}) {
    return Valtix.validateFieldsSync($valtixFields, options: options);
  }
}
