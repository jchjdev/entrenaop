import 'package:trainer_access/legal/adult_registration.dart';

int ageOnDate(DateTime birthDate, DateTime date) {
  var age = date.year - birthDate.year;
  if (date.month < birthDate.month ||
      (date.month == birthDate.month && date.day < birthDate.day)) {
    age--;
  }
  return age;
}

DateTime latestAdultBirthDate(DateTime today) {
  final candidate = DateTime(
    today.year - minimumRegistrationAge,
    today.month,
    today.day,
  );
  // El 29 de febrero se normaliza al 1 de marzo en años no bisiestos.
  return candidate.month == today.month
      ? candidate
      : DateTime(candidate.year, candidate.month, 0);
}

bool validProfileBirthDate(DateTime birthDate, DateTime today) {
  final age = ageOnDate(birthDate, today);
  return age >= minimumRegistrationAge && age <= 120;
}
