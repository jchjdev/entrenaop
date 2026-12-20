import 'package:supabase_flutter/supabase_flutter.dart';

import 'authenticated_rpc.dart';
import 'application/trainer_appointments.dart';
export 'application/trainer_appointments.dart';

class SupabaseTrainerAppointmentRepository
    implements TrainerAppointmentRepository {
  const SupabaseTrainerAppointmentRepository(
    this.client,
    this.owner, {
    required this.forTrainer,
  });
  final SupabaseClient client;
  final String owner;
  final bool forTrainer;
  Future<dynamic> _rpc(String name, Map<String, dynamic> params) =>
      authenticatedTrainerRpc(
        client,
        owner,
        name,
        params: {'p_expected_owner': owner, ...params},
      );
  Map<String, dynamic> _row(dynamic value) =>
      Map<String, dynamic>.from(value as Map);
  @override
  Future<AppointmentPage> list({
    DateTime? from,
    DateTime? to,
    TrainerAppointment? after,
    bool history = false,
  }) async {
    final result = _row(
      await _rpc(
        forTrainer ? 'list_trainer_appointments' : 'list_my_appointments',
        {
          if (forTrainer) ...{
            'p_from': appointmentDay(from!),
            'p_to': appointmentDay(to!),
          } else
            'p_history': history,
          'p_after_at': after?.startsAt.toUtc().toIso8601String(),
          'p_after_id': after?.id,
        },
      ),
    );
    return AppointmentPage(
      (result['items'] as List)
          .map((r) => TrainerAppointment.fromJson(_row(r)))
          .toList(),
      hasMore: result['has_more'] == true,
    );
  }

  @override
  Future<TrainerAppointment> get(String id) async =>
      TrainerAppointment.fromJson(
        _row(
          await _rpc(
            forTrainer ? 'get_trainer_appointment' : 'get_my_appointment',
            {'p_id': id},
          ),
        ),
      );
  @override
  Future<AppointmentSaveResult> save(
    AppointmentDraft value, {
    bool allowOverlap = false,
  }) async {
    if (!forTrainer) {
      throw StateError('Solo el preparador puede crear o mover citas.');
    }
    final error = value.validationError;
    if (error != null) throw FormatException(error);
    final row = _row(
      await _rpc('save_trainer_appointment', {
        'p_id': value.id,
        'p_revision': value.revision,
        'p_relation': value.relationId,
        'p_title': value.title.trim(),
        'p_day': appointmentDay(value.day),
        'p_minute': value.minute,
        'p_duration': value.durationMinutes,
        'p_timezone': value.timezone,
        'p_location': value.location.trim(),
        'p_suggestion': value.suggestedReminder,
        'p_overlap': allowOverlap,
      }),
    );
    return AppointmentSaveResult(
      requiresConfirmation: row['requires_confirmation'] == true,
      appointment: row['appointment'] == null
          ? null
          : TrainerAppointment.fromJson(_row(row['appointment'])),
    );
  }

  @override
  Future<AppointmentSaveResult> move(
    TrainerAppointment value,
    DateTime day,
    int minute, {
    bool allowOverlap = false,
  }) async {
    if (!forTrainer) throw StateError('Solo el preparador puede mover citas.');
    final row = _row(
      await _rpc('move_trainer_appointment', {
        'p_id': value.id,
        'p_revision': value.revision,
        'p_day': appointmentDay(day),
        'p_minute': minute,
        'p_overlap': allowOverlap,
      }),
    );
    return AppointmentSaveResult(
      requiresConfirmation: row['requires_confirmation'] == true,
      appointment: row['appointment'] == null
          ? null
          : TrainerAppointment.fromJson(_row(row['appointment'])),
    );
  }

  @override
  Future<TrainerAppointment> cancel(TrainerAppointment value) async {
    if (!forTrainer) {
      throw StateError('Solo el preparador puede cancelar la cita.');
    }
    return TrainerAppointment.fromJson(
      _row(
        await _rpc('cancel_trainer_appointment', {
          'p_id': value.id,
          'p_revision': value.revision,
        }),
      ),
    );
  }

  @override
  Future<TrainerAppointment> reminder(
    TrainerAppointment value,
    int minutes,
  ) async => TrainerAppointment.fromJson(
    _row(
      await _rpc('set_my_appointment_reminder', {
        'p_id': value.id,
        'p_revision': value.revision,
        'p_reminder_revision': value.reminderRevision,
        'p_minutes': minutes,
      }),
    ),
  );
}
