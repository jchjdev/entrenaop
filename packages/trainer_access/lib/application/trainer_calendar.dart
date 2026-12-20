class TrainerCalendarSharing {
  const TrainerCalendarSharing({
    required this.enabled,
    required this.revision,
    required this.activeTrainers,
    required this.maxActiveTrainers,
    this.resultsEnabled = false,
  });
  factory TrainerCalendarSharing.fromJson(Map<String, dynamic> json) =>
      TrainerCalendarSharing(
        enabled: json['enabled'] == true,
        revision: (json['revision'] as num).toInt(),
        activeTrainers: (json['active_trainers'] as num).toInt(),
        maxActiveTrainers: (json['max_active_trainers'] as num).toInt(),
        resultsEnabled:
            json['enabled'] == true && json['results_enabled'] == true,
      );
  final bool enabled;
  final bool resultsEnabled;
  final int revision, activeTrainers, maxActiveTrainers;
}

abstract interface class TrainerCalendarSharingRepository {
  Future<TrainerCalendarSharing> get();
  Future<TrainerCalendarSharing> set(bool enabled, int expectedRevision);
}

abstract interface class TrainerResultSharingRepository {
  Future<TrainerCalendarSharing> setResults(bool enabled, int expectedRevision);
}

class SharedCalendarEntry {
  SharedCalendarEntry.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      date = DateTime.parse(json['scheduled_date'] as String),
      time = json['scheduled_time'] as String?,
      name = json['template_name'] as String,
      minutes = (json['estimated_duration_minutes'] as num?)?.toInt(),
      source = json['source'] as String,
      status = json['status'] as String,
      own = json['is_own'] == true,
      trainerName = json['trainer_name'] as String?,
      relationActive = json['relation_active'] == true,
      running = json['is_running'] == true,
      hasResult = json['has_result'] == true;
  final String id, name, source, status;
  final String? trainerName, time;
  final DateTime date;
  final int? minutes;
  final bool own, relationActive, running;
  final bool hasResult;
}

class SharedCalendarPage {
  SharedCalendarPage.fromJson(Map<String, dynamic> json)
    : shared = json['shared'] == true,
      hasMore = json['has_more'] == true,
      entries = (json['items'] as List)
          .map(
            (e) => SharedCalendarEntry.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      coaches = (json['coaches'] as List)
          .map(
            (e) => '${(e as Map)['name']}${e['is_you'] == true ? ' (tú)' : ''}',
          )
          .toList();
  final bool shared, hasMore;
  final List<SharedCalendarEntry> entries;
  final List<String> coaches;
}

abstract interface class TrainerSharedCalendarRepository {
  Future<SharedCalendarPage> calendar(
    String clientId,
    DateTime from,
    DateTime to, {
    SharedCalendarEntry? after,
  });
  Future<Map<String, dynamic>> workout(String clientId, String scheduledId);
}

abstract interface class TrainerSharedWorkoutResultRepository {
  Future<Map<String, dynamic>?> result(String clientId, String scheduledId);
}
