import 'trainer_assignment.dart';

String agendaDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class TrainerAgendaItem {
  TrainerAgendaItem.fromJson(Map<String, dynamic> row)
    : assignment = TrainerAssignment.fromJson(row),
      clientId = row['client_id'] as String,
      clientName = row['client_name'] as String;
  final TrainerAssignment assignment;
  final String clientId, clientName;
}

abstract class TrainerAgendaRepository {
  Future<List<TrainerAgendaItem>> range(
    DateTime from,
    DateTime to, {
    TrainerAgendaItem? after,
    TrainerAssignmentVisibility visibility =
        TrainerAssignmentVisibility.current,
  });
}
