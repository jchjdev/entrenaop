import 'package:supabase_flutter/supabase_flutter.dart';

import 'authenticated_rpc.dart';
import 'repository_failure.dart';
import 'repository_rpc.dart';
import 'application/trainer_access.dart';
export 'application/trainer_access.dart';

class SupabaseTrainerRepository implements TrainerRepository {
  SupabaseTrainerRepository(this.client, {required this.userId});
  final SupabaseClient client;
  final String userId;

  void _checkIdentity() {
    if (client.auth.currentUser?.id != userId) {
      throw StateError('La cuenta ha cambiado.');
    }
  }

  Future<dynamic> _rpc(String name, [Json? params]) async {
    _checkIdentity();
    final result = await authenticatedTrainerRpc(
      client,
      userId,
      name,
      params: params,
    );
    _checkIdentity();
    return result;
  }

  Json _json(dynamic data) => Json.from(data as Map);
  @override
  Future<List<TrainerClient>> clients({
    TrainerClientState state = TrainerClientState.active,
    TrainerClient? before,
  }) async => (await _rpc('list_trainer_clients', {
    'p_state': state.name,
    'p_before_at': before?.updatedAt.toUtc().toIso8601String(),
    'p_before_client_id': before?.personId,
  }) as List).map((v) => TrainerClient.fromJson(_json(v))).toList();
  @override
  Future<void> archiveClient(String clientId, {required bool archived}) async {
    await _rpc('archive_trainer_client', {
      'p_client_id': clientId,
      'p_archived': archived,
    });
  }

  @override
  Future<List<TrainerRelation>> clientRelations(
    String clientId, {
    TrainerRelation? before,
  }) async => (await _rpc('get_trainer_client_relations', {
    'p_client_id': clientId,
    'p_before_at': before?.acceptedAt.toUtc().toIso8601String(),
    'p_before_id': before?.id,
  }) as List).map((v) => TrainerRelation.fromJson(_json(v))).toList();
  @override
  Future<List<ManagedTrainer>> managedTrainers({String? afterId}) async =>
      (await _rpc('list_managed_trainers', {'p_after_id': afterId}) as List)
          .map((v) => ManagedTrainer.fromJson(_json(v)))
          .toList();
  @override
  Future<TrainerAccess> access() async =>
      TrainerAccess.fromJson(_json(await _rpc('get_trainer_access')));
  @override
  Future<List<TrainerRelation>> relations({
    required bool asTrainer,
    bool ended = false,
    TrainerRelation? before,
  }) async => (await _rpc('list_my_trainer_relations', {
    'p_as_trainer': asTrainer,
    'p_ended': ended,
    'p_before_at': before?.acceptedAt.toUtc().toIso8601String(),
    'p_before_id': before?.id,
  }) as List).map((v) => TrainerRelation.fromJson(_json(v))).toList();
  @override
  Future<List<TrainerInvitation>> invitations({
    TrainerInvitation? before,
  }) async {
    _checkIdentity();
    var query = client
        .from('trainer_invitations')
        .select(
          'id,created_at,expires_at,revoked_at,accepted_at,recipient_email',
        )
        .eq('trainer_id', userId);
    // Cursor compuesto para no omitir invitaciones con la misma fecha.
    if (before != null) {
      query = query.or(
        'created_at.lt.${before.createdAt.toUtc().toIso8601String()},and(created_at.eq.${before.createdAt.toUtc().toIso8601String()},id.lt.${before.id})',
      );
    }
    final result = await query
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .limit(50);
    _checkIdentity();
    return result.map((v) => TrainerInvitation.fromJson(v)).toList();
  }

  @override
  Future<void> createInvitation(TrainerInvitationDraft draft) async {
    await _rpc(
      draft.recipientEmail == null
          ? 'create_trainer_invitation'
          : 'create_trainer_invitation_for_email',
      {
        'p_id': draft.id,
        'p_secret': draft.secret,
        if (draft.recipientEmail != null) ...{
          'p_expected_owner': userId,
          'p_recipient_email': draft.recipientEmail,
        },
      },
    );
  }

  @override
  Future<TrainerInvitationPreview> preview(String secret) async =>
      TrainerInvitationPreview.fromJson(
        _json(await _rpc('preview_trainer_invitation', {'p_secret': secret})),
      );
  @override
  Future<void> accept(String secret) async {
    await _rpc('accept_trainer_invitation', {'p_secret': secret});
  }

  @override
  Future<void> cancelInvitation(String id) async {
    await _rpc('cancel_trainer_invitation', {'p_id': id});
  }

  @override
  Future<void> endRelation(String id) async {
    await _rpc('end_trainer_relation', {'p_id': id});
  }

  @override
  Future<TrainerManagement> management(String trainerId) async =>
      TrainerManagement.fromJson(
        _json(
          await _rpc('get_trainer_management_status', {
            'p_trainer_id': trainerId,
          }),
        ),
      );
  @override
  Future<TrainerAccess> changeAccess(TrainerAccessChange change) async =>
      TrainerAccess.fromJson(
        _json(
          await _rpc(
            change.directoryEnabled == null
                ? 'admin_set_trainer_access'
                : 'admin_set_trainer_access_with_directory',
            {
              'p_trainer_id': change.trainerId,
              'p_client_limit': change.limit,
              'p_enabled': change.enabled,
              'p_expected_revision': change.revision,
              'p_reason': change.reason,
              'p_valid_until': change.validUntil?.toUtc().toIso8601String(),
              if (change.directoryEnabled != null)
                'p_directory_enabled': change.directoryEnabled,
            },
          ),
        ),
      );

  @override
  Future<TrainerAccess> changeSuspension(
    TrainerSuspensionChange change,
  ) async => TrainerAccess.fromJson(
    _json(
      await _rpc('admin_set_trainer_suspension', {
        'p_trainer_id': change.trainerId,
        'p_suspended': change.suspended,
        'p_expected_revision': change.revision,
        'p_reason': change.reason,
      }),
    ),
  );

  @override
  Future<DirectoryModerationStatus> moderateDirectoryProfile(
    String trainerId, {
    required bool suspend,
    required int revision,
    required String reason,
  }) async => DirectoryModerationStatus.fromJson(
    _json(
      await _rpc('directory_moderate_profile', {
        'p_expected_owner': userId,
        'p_trainer_id': trainerId,
        'p_suspend': suspend,
        'p_expected_revision': revision,
        'p_reason': reason,
      }),
    ),
  );
}

String trainerError(Object error) {
  final kind = switch (error) {
    RepositoryFailure(:final kind) => kind,
    PostgrestException(:final code) => repositoryFailureKind(code),
    _ => null,
  };
  if (kind != null) {
    return switch (kind) {
      RepositoryFailureKind.duplicate =>
        'El alumno ya tiene un preparador activo. Actualiza el vínculo.',
      RepositoryFailureKind.constraint => 'El cupo no permite esta operación. Actualiza los clientes y el acceso.',
      RepositoryFailureKind.conflict =>
        'Los datos han cambiado. Actualiza antes de volver a guardar.',
      RepositoryFailureKind.forbidden =>
        'Esta cuenta no tiene acceso a esta operación o el acceso ha caducado.',
      RepositoryFailureKind.invalidInput =>
        'La invitación o los datos ya no son válidos. Revísalos y actualiza.',
      _ => 'No se ha podido confirmar la operación. Puedes reintentarlo.',
    };
  }
  return 'No se ha podido confirmar la operación. Comprueba la conexión y reintenta.';
}
