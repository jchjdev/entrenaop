String appointmentDay(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

class TrainerAppointment {
  TrainerAppointment.fromJson(Map<String, dynamic> row)
    : id = row['id'] as String,
      relationId = row['relation_id'] as String,
      trainerId = row['trainer_id'] as String,
      clientId = row['client_id'] as String,
      trainerName = row['trainer_name'] as String,
      clientName = row['client_name'] as String,
      title = row['title'] as String,
      startsAt = DateTime.parse(row['starts_at'] as String),
      // Hora civil en la zona de la cita; no reinterpretarla en la del teléfono.
      localStart = DateTime.parse(row['local_start'] as String),
      calendarStart = DateTime.parse(
        (row['calendar_start'] ?? row['local_start']) as String,
      ),
      calendarEnd = row['calendar_end'] == null
          ? DateTime.parse(
              row['local_start'] as String,
            ).add(Duration(minutes: (row['duration_minutes'] as num).toInt()))
          : DateTime.parse(row['calendar_end'] as String),
      calendarTimezone =
          (row['calendar_timezone'] ?? row['timezone']) as String,
      durationMinutes = (row['duration_minutes'] as num).toInt(),
      timezone = row['timezone'] as String,
      location = row['location'] as String,
      status = row['status'] as String,
      revision = (row['revision'] as num).toInt(),
      suggestedReminder = (row['suggested_reminder'] as num).toInt(),
      studentReminder = (row['student_reminder'] as num).toInt(),
      reminderRevision = (row['reminder_revision'] as num).toInt(),
      editable = row['editable'] == true,
      canRemind = row['can_remind'] == true;
  final String id, relationId, trainerId, clientId, trainerName, clientName;
  final String title, timezone, location, status;
  final DateTime startsAt, localStart;
  final DateTime calendarStart, calendarEnd;
  final String calendarTimezone;
  final int durationMinutes,
      revision,
      suggestedReminder,
      studentReminder,
      reminderRevision;
  final bool editable, canRemind;
  bool get cancelled => status == 'cancelled';
  int get minute => localStart.hour * 60 + localStart.minute;
  String get timeLabel =>
      '${localStart.hour.toString().padLeft(2, '0')}:${localStart.minute.toString().padLeft(2, '0')}';
  String get dateLabel =>
      '${localStart.day}/${localStart.month}/${localStart.year}';
}

class AppointmentDraft {
  const AppointmentDraft({
    required this.id,
    required this.relationId,
    required this.title,
    required this.day,
    required this.minute,
    required this.durationMinutes,
    required this.timezone,
    this.revision = 0,
    this.location = '',
    this.suggestedReminder = 0,
  });
  factory AppointmentDraft.fromAppointment(
    TrainerAppointment value, {
    DateTime? day,
    int? minute,
  }) => AppointmentDraft(
    id: value.id,
    relationId: value.relationId,
    title: value.title,
    day: day ?? value.localStart,
    minute: minute ?? value.minute,
    durationMinutes: value.durationMinutes,
    timezone: value.timezone,
    revision: value.revision,
    location: value.location,
    suggestedReminder: value.suggestedReminder,
  );
  final String id, relationId, title, timezone, location;
  final DateTime day;
  final int minute, durationMinutes, revision, suggestedReminder;
  String? get validationError {
    if (title.trim().isEmpty || title.trim().length > 120) {
      return 'Escribe un motivo de hasta 120 caracteres.';
    }
    if (minute < 0 ||
        minute > 1439 ||
        durationMinutes < 15 ||
        durationMinutes > 720) {
      return 'Revisa la hora y la duración (15 a 720 minutos).';
    }
    if (location.trim().length > 500 ||
        timezone.isEmpty ||
        !const [0, 30, 1440].contains(suggestedReminder)) {
      return 'Revisa el lugar y el recordatorio.';
    }
    return null;
  }
}

class AppointmentPage {
  const AppointmentPage(this.items, {this.hasMore = false});
  final List<TrainerAppointment> items;
  final bool hasMore;
}

class AppointmentSaveResult {
  const AppointmentSaveResult({
    this.appointment,
    this.requiresConfirmation = false,
  });
  final TrainerAppointment? appointment;
  final bool requiresConfirmation;
}

abstract interface class TrainerAppointmentRepository {
  Future<AppointmentPage> list({
    DateTime? from,
    DateTime? to,
    TrainerAppointment? after,
    bool history = false,
  });
  Future<TrainerAppointment> get(String id);
  Future<AppointmentSaveResult> save(
    AppointmentDraft value, {
    bool allowOverlap = false,
  });
  Future<AppointmentSaveResult> move(
    TrainerAppointment value,
    DateTime day,
    int minute, {
    bool allowOverlap = false,
  });
  Future<TrainerAppointment> cancel(TrainerAppointment value);
  Future<TrainerAppointment> reminder(TrainerAppointment value, int minutes);
}
