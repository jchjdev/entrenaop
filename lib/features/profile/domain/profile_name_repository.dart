String normalizeProfileName(String value) =>
    value.trim().replaceAll(RegExp(r'\s+'), ' ');

String? validateProfileName(String value) {
  final name = normalizeProfileName(value);
  if (name.isEmpty ||
      name.runes.length > 100 ||
      RegExp(r'[\x00-\x1f\x7f]').hasMatch(value)) {
    return 'Escribe un nombre de entre 1 y 100 caracteres, sin saltos de línea.';
  }
  return null;
}

abstract class ProfileNameRepository {
  Future<String> save(String ownerId, String name);
}
