import 'dart:math';

typedef Json = Map<String, dynamic>;
DateTime? _date(dynamic value) =>
    value == null ? null : DateTime.parse(value as String);

class TrainerAccess {
  TrainerAccess.fromJson(Json json)
    : trainerId = json['trainer_id'] as String,
      enabled = json['enabled'] == true,
      suspended = json['suspended'] == true,
      effective = json['effective'] == true,
      limit = (json['client_limit'] as num).toInt(),
      activeClients = (json['active_clients'] as num).toInt(),
      revision = (json['revision'] as num).toInt(),
      validUntil = _date(json['valid_until']);
  final String trainerId;
  final bool enabled, effective, suspended;
  final int limit, activeClients, revision;
  final DateTime? validUntil;
  bool get full => activeClients >= limit;
  String get status => suspended
      ? 'Acceso profesional suspendido'
      : effective
      ? (full ? 'Cupo completo' : 'Acceso activo')
      : enabled
      ? 'Acceso caducado'
      : 'Acceso profesional inactivo';
}

class TrainerRelation {
  TrainerRelation.fromJson(Json json)
    : id = json['id'] as String,
      isSelf = json['is_self'] == true,
      personId = json['person_id'] as String,
      name = json['person_name'] as String,
      acceptedAt = DateTime.parse(json['accepted_at'] as String),
      endedAt = _date(json['ended_at']);
  final String id, personId, name;
  final bool isSelf;
  final DateTime acceptedAt;
  final DateTime? endedAt;
}

enum TrainerClientState { active, inactive, archived }

class TrainerClient {
  TrainerClient.fromJson(Json json)
    : personId = json['person_id'] as String,
      profilePhotoPath = json['profile_photo_path'] as String?,
      isSelf = json['is_self'] == true,
      name = json['person_name'] as String,
      createdAt = DateTime.parse(json['created_at'] as String),
      updatedAt = DateTime.parse(json['updated_at'] as String),
      acceptedAt = DateTime.parse(json['accepted_at'] as String),
      endedAt = _date(json['ended_at']),
      archivedAt = _date(json['archived_at']),
      activeRelationId = json['active_relation_id'] as String?,
      episodeCount = (json['episode_count'] as num).toInt();
  final String personId, name;
  final String? profilePhotoPath;
  final bool isSelf;
  final String? activeRelationId;
  final DateTime createdAt, updatedAt, acceptedAt;
  final DateTime? endedAt, archivedAt;
  final int episodeCount;
  bool get active => activeRelationId != null;
}

class TrainerInvitation {
  TrainerInvitation.fromJson(Json json)
    : id = json['id'] as String,
      createdAt = DateTime.parse(json['created_at'] as String),
      expiresAt = DateTime.parse(json['expires_at'] as String),
      revokedAt = _date(json['revoked_at']),
      acceptedAt = _date(json['accepted_at']),
      recipientEmail = json['recipient_email'] as String?;
  final String? recipientEmail;
  final String id;
  final DateTime createdAt, expiresAt;
  final DateTime? revokedAt, acceptedAt;
  String get status => acceptedAt != null
      ? 'Aceptada'
      : revokedAt != null
      ? 'Cancelada'
      : expiresAt.isBefore(DateTime.now())
      ? 'Caducada'
      : 'Pendiente';
  bool get canCancel => acceptedAt == null && revokedAt == null;
}

class TrainerInvitationPreview {
  TrainerInvitationPreview.fromJson(Json json)
    : trainerId = json['trainer_id'] as String,
      name = (json['trainer_name'] as String?)?.trim() ?? 'Tu preparador',
      expiresAt = DateTime.parse(json['expires_at'] as String);
  final String trainerId, name;
  final DateTime expiresAt;
}

class DirectoryModerationStatus {
  DirectoryModerationStatus.fromJson(Json json)
    : suspended = json['suspended'] == true,
      revision = (json['revision'] as num).toInt();

  final bool suspended;
  final int revision;
}

class TrainerManagement {
  TrainerManagement.fromJson(Json json)
    : access = TrainerAccess.fromJson(Json.from(json['access'] as Map)),
      enabled = json['manual_access_enabled'] == true,
      manualEnabled = json['manual_enabled'] == true,
      manualDirectoryEnabled = json['manual_directory_enabled'] == true,
      directorySource = json['directory_source'] as String?,
      manualLimit = (json['manual_client_limit'] as num?)?.toInt() ?? 1,
      manualValidUntil = _date(json['manual_valid_until']),
      suspensionReason = json['suspension_reason'] as String?,
      directoryModeration = json['directory_moderation'] is Map
          ? DirectoryModerationStatus.fromJson(
              Json.from(json['directory_moderation'] as Map),
            )
          : null;
  final TrainerAccess access;
  final bool enabled;
  final bool manualEnabled;
  final bool manualDirectoryEnabled;
  final String? directorySource;
  final int manualLimit;
  final DateTime? manualValidUntil;
  final String? suspensionReason;
  final DirectoryModerationStatus? directoryModeration;
}

// Identidad y secreto se conservan juntos en memoria al reintentar una creación
// incierta. El secreto solo viaja en el fragmento del enlace compartido;
// no debe aparecer en peticiones HTTP de página, registros o mensajes de error.
class TrainerInvitationDraft {
  const TrainerInvitationDraft(this.id, this.secret, {this.recipientEmail});
  factory TrainerInvitationDraft.secure({String? recipientEmail}) {
    final random = Random.secure();
    final bytes = List.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 15) | 64;
    bytes[8] = (bytes[8] & 63) | 128;
    String hex(List<int> values) =>
        values.map((v) => v.toRadixString(16).padLeft(2, '0')).join();
    final uuid = hex(bytes);
    return TrainerInvitationDraft(
      '${uuid.substring(0, 8)}-${uuid.substring(8, 12)}-${uuid.substring(12, 16)}-${uuid.substring(16, 20)}-${uuid.substring(20)}',
      hex(List.generate(32, (_) => random.nextInt(256))),
      recipientEmail: recipientEmail?.trim().toLowerCase(),
    );
  }
  final String id, secret;
  final String? recipientEmail;
}

class TrainerAccessChange {
  const TrainerAccessChange({
    required this.trainerId,
    required this.limit,
    required this.enabled,
    required this.revision,
    required this.reason,
    this.validUntil,
    this.directoryEnabled,
  });
  final String trainerId, reason;
  final int limit, revision;
  final bool enabled;
  final DateTime? validUntil;
  final bool? directoryEnabled;
}

class TrainerSuspensionChange {
  const TrainerSuspensionChange({
    required this.trainerId,
    required this.suspended,
    required this.revision,
    required this.reason,
  });
  final String trainerId, reason;
  final bool suspended;
  final int revision;
}

class ManagedTrainer {
  ManagedTrainer.fromJson(Json json)
    : id = json['trainer_id'] as String,
      name = json['name'] as String? ?? 'Usuario de EntrenaOP',
      email = json['email'] as String? ?? '',
      enabled = json['enabled'] == true,
      suspended = json['suspended'] == true,
      limit = (json['client_limit'] as num).toInt(),
      activeClients = (json['active_clients'] as num).toInt(),
      validUntil = _date(json['valid_until']);
  final String id, name, email;
  final bool enabled, suspended;
  final int limit, activeClients;
  final DateTime? validUntil;
  String get status => suspended
      ? 'Suspendido'
      : !enabled
      ? 'Inactivo'
      : validUntil != null && !validUntil!.isAfter(DateTime.now())
      ? 'Caducado'
      : 'Habilitado';
}

abstract class TrainerRepository {
  Future<List<TrainerClient>> clients({
    TrainerClientState state = TrainerClientState.active,
    TrainerClient? before,
  });
  Future<void> archiveClient(String clientId, {required bool archived});
  Future<List<TrainerRelation>> clientRelations(
    String clientId, {
    TrainerRelation? before,
  });
  Future<List<ManagedTrainer>> managedTrainers({String? afterId});
  Future<TrainerAccess> access();
  Future<List<TrainerRelation>> relations({
    required bool asTrainer,
    bool ended = false,
    TrainerRelation? before,
  });
  Future<List<TrainerInvitation>> invitations({TrainerInvitation? before});
  Future<void> createInvitation(TrainerInvitationDraft draft);
  Future<TrainerInvitationPreview> preview(String secret);
  Future<void> accept(String secret);
  Future<void> cancelInvitation(String id);
  Future<void> endRelation(String id);
  Future<TrainerManagement> management(String trainerId);
  Future<TrainerAccess> changeAccess(TrainerAccessChange change);
  Future<TrainerAccess> changeSuspension(TrainerSuspensionChange change);
  Future<DirectoryModerationStatus> moderateDirectoryProfile(
    String trainerId, {
    required bool suspend,
    required int revision,
    required String reason,
  });
}

String trainerDate(DateTime date) {
  final local = date.toLocal();
  return '${local.day}/${local.month}/${local.year}';
}
