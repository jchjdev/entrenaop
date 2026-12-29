const minimumRegistrationAge = 18;
const adultConfirmationRequired =
    'Confirma que tienes 18 años o más para crear una cuenta.';

String? validateAdultConfirmation(bool? confirmed) =>
    confirmed == true ? null : adultConfirmationRequired;

void requireAdultConfirmation(bool confirmed) {
  if (validateAdultConfirmation(confirmed) != null) {
    throw const FormatException(adultConfirmationRequired);
  }
}
