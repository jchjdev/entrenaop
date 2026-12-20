class TrainerTechniquePending {
  const TrainerTechniquePending({
    required this.id,
    required this.assignmentId,
    required this.createdAt,
    required this.clientName,
    required this.name,
    this.clientId,
  });

  factory TrainerTechniquePending.fromJson(Map<String, dynamic> row) =>
      TrainerTechniquePending(
        id: row['id'] as String,
        assignmentId: row['assignment_id'] as String,
        clientId: row['client_id'] as String?,
        clientName: row['client_name'] as String,
        name: row['template_name'] as String,
        createdAt: DateTime.parse(row['created_at'] as String),
      );

  static const pageSize = 50;
  final String id, assignmentId, clientName, name;
  final String? clientId;
  final DateTime createdAt;
}
