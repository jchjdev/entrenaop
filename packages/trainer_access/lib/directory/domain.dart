import 'locations.dart';

/// Reglas del directorio, independientes de Flutter y del proveedor de datos.
enum DirectoryVisibility { app, appGuest, web }

enum DirectoryMode { online, presencial, ambas }

class DirectoryProfile {
  const DirectoryProfile({
    required this.id,
    required this.name,
    required this.description,
    required this.specialties,
    required this.services,
    required this.mode,
    required this.city,
    required this.visibility,
    this.photoPath,
    this.email = '',
    this.website = '',
    this.whatsapp = '',
    this.price = '',
    this.accepting = true,
    this.favorite = false,
    this.appContactEnabled = false,
    this.contactAvailable = false,
    this.isOwner = false,
    this.provinceCode = '',
    this.island = '',
    this.specialtyIds,
    this.legacySpecialties = const [],
  });
  final String id, name, description, city, email, website, whatsapp, price;
  final String provinceCode, island;
  DirectoryProvince? get province => directoryProvince(provinceCode);
  String get locationLabel => [
    city.trim(),
    island,
    province?.name ?? '',
  ].where((part) => part.isNotEmpty).toSet().join(' · ');
  final List<String> specialties, services;
  final List<String>? specialtyIds;
  final List<String> legacySpecialties;
  final String? photoPath;
  final DirectoryMode mode;
  final DirectoryVisibility visibility;
  final bool accepting, favorite;
  final bool appContactEnabled, isOwner;
  final bool contactAvailable;

  List<({String label, Uri uri})> get contacts => [
    if (email.isNotEmpty)
      (label: 'Correo', uri: Uri(scheme: 'mailto', path: email)),
    if (website.isNotEmpty) (label: 'Web', uri: Uri.parse(website)),
    if (whatsapp.isNotEmpty)
      (label: 'WhatsApp', uri: Uri.https('wa.me', '/$whatsapp')),
  ];

  String? validate({required bool publishing, required bool consent}) {
    if (name.trim().isEmpty || name.trim().length > 80) {
      return 'Indica un nombre de hasta 80 caracteres.';
    }
    if (description.trim().isEmpty || description.trim().length > 1200) {
      return 'Escribe una descripción de hasta 1.200 caracteres.';
    }
    if (specialtyIds case final ids?) {
      if (ids.isEmpty ||
          ids.length > maxDirectorySpecialties ||
          ids.toSet().length != ids.length) {
        return 'Elige entre una y ocho especialidades.';
      }
    }
    for (final tags in [if (specialtyIds == null) specialties, services]) {
      if (tags.isEmpty ||
          tags.length > 8 ||
          tags.any((v) => v.trim().isEmpty || v.length > 60)) {
        return 'Indica entre una y ocho especialidades y servicios, de hasta 60 caracteres cada uno.';
      }
    }
    if (provinceCode.isNotEmpty && province == null) {
      return 'Elige una provincia del listado.';
    }
    if (island.isNotEmpty && !(province?.islands.contains(island) ?? false)) {
      return 'Elige una isla de la provincia seleccionada.';
    }
    if (city.length > 80) {
      return 'La localidad admite hasta 80 caracteres.';
    }
    if (mode != DirectoryMode.online &&
        city.trim().isEmpty &&
        province == null) {
      return 'Indica la provincia del servicio presencial. La localidad es opcional.';
    }
    if (price.length > 120) {
      return 'El precio orientativo admite hasta 120 caracteres.';
    }
    if (email.isNotEmpty &&
        (email.length > 254 ||
            !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email))) {
      return 'Revisa el correo profesional.';
    }
    final uri = Uri.tryParse(website);
    if (website.isNotEmpty &&
        (website.length > 500 ||
            uri == null ||
            uri.scheme != 'https' ||
            uri.host.isEmpty ||
            uri.userInfo.isNotEmpty)) {
      return 'Utiliza una web HTTPS sin credenciales.';
    }
    if (whatsapp.isNotEmpty && !RegExp(r'^[0-9]{8,15}$').hasMatch(whatsapp)) {
      return 'Indica WhatsApp con prefijo de país, solo números.';
    }
    if (email.isEmpty && website.isEmpty && whatsapp.isEmpty) {
      return 'Elige al menos un contacto profesional.';
    }
    if (publishing && photoPath == null) {
      return 'Añade una foto antes de publicar.';
    }
    if (publishing && !consent) {
      return 'Acepta expresamente la publicación de estos datos.';
    }
    return null;
  }
}

class DirectoryOwnerProfile {
  const DirectoryOwnerProfile({
    required this.profile,
    required this.revision,
    required this.eligible,
    required this.published,
    required this.blocked,
    required this.consent,
    required this.enabled,
    this.pilotUntil,
    this.webAllowed = true,
    this.appGuestAllowed = false,
  });
  final DirectoryProfile? profile;
  final int revision;
  final bool eligible, published, blocked, consent, enabled;
  final DateTime? pilotUntil;
  final bool webAllowed;
  final bool appGuestAllowed;
}

class DirectoryPage {
  const DirectoryPage(this.items, this.next);
  final List<DirectoryProfile> items;
  final String? next;
}

const maxDirectorySpecialties = 8;

class DirectorySpecialty {
  const DirectorySpecialty(this.id, this.name);
  final String id, name;
}

enum SpecialtySuggestionState { pending, approved, declined }

class DirectorySpecialtySuggestion {
  const DirectorySpecialtySuggestion({
    required this.id,
    required this.name,
    required this.details,
    required this.state,
    required this.note,
    this.approvedName,
    this.proposer,
  });

  final String id, name, details, note;
  final SpecialtySuggestionState state;
  final String? approvedName, proposer;
}

abstract interface class DirectorySpecialtySuggestions {
  Future<List<DirectorySpecialtySuggestion>> mySpecialtySuggestions();
  Future<void> suggestSpecialty(String name, String details);
}

abstract interface class DirectorySpecialtyReview {
  Future<List<DirectorySpecialty>> specialtyCatalog();
  Future<List<DirectorySpecialtySuggestion>> pendingSpecialtySuggestions();
  Future<void> reviewSpecialtySuggestion(
    String id, {
    required bool approve,
    String? existingId,
    String? name,
    required String note,
  });
}

enum DirectoryReportReason {
  explicit,
  harassment,
  impersonation,
  spam,
  misleading,
  other,
}

class DirectoryReport {
  const DirectoryReport({
    required this.id,
    required this.profile,
    required this.reason,
    required this.details,
    required this.status,
    required this.suspended,
  });
  final String id, reason, details, status;
  final DirectoryProfile profile;
  final bool suspended;
}

abstract class DirectoryRepository {
  bool get signedIn;
  Future<List<DirectorySpecialty>> specialtyCatalog();
  Future<DirectoryPage> search({
    String query = '',
    DirectoryMode? mode,
    String city = '',
    bool favorites = false,
    String? after,
    Set<String> specialtyIds = const {},
  });
  Future<DirectoryProfile> profile(String id);
  Future<void> favorite(String id, bool value);
  Future<void> report(String id, DirectoryReportReason reason, String details);
  Future<DirectoryOwnerProfile> own();
  Future<DirectoryOwnerProfile> save(
    DirectoryProfile profile, {
    required int revision,
    required bool published,
    required bool consent,
  });
  Future<List<DirectoryReport>> reports({String? after});
  Future<void> moderate(
    String reportId, {
    required bool suspend,
    required String reason,
  });
}

class DirectoryFailure implements Exception {
  const DirectoryFailure(this.message);
  final String message;
}

String directoryError(Object error) => error is FormatException
    ? error.message
    : error is DirectoryFailure
    ? error.message
    : 'No se pudo confirmar la operación. Comprueba la conexión y reintenta.';
