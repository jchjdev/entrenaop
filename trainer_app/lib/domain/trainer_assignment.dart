enum TrainerAssignmentVisibility {
  current('Habitual'),
  withdrawn('Retiradas'),
  archived('Archivadas'),
  all('Todas');

  const TrainerAssignmentVisibility(this.label);
  final String label;

  // El calendario compartido no expone el archivo interno del preparador.
  bool includesSharedStatus(String status) => switch (this) {
    current => status != 'cancelled',
    withdrawn => status == 'cancelled',
    archived => false,
    all => true,
  };
}

enum TrainerAssignmentLifecycleAction { archive, restore, delete }

class TrainerAssignment {
  TrainerAssignment.fromJson(Map<String, dynamic> row)
    : id = row['id'] as String,
      templateId = row['template_id'] as String,
      name = row['template_name'] as String,
      version = row['template_version'] as int,
      date = DateTime.parse(row['scheduled_date'] as String),
      createdAt = DateTime.parse(row['created_at'] as String),
      status = row['status'] as String,
      executionId = row['execution_id'] as String?,
      note = row['note'] as String?,
      revision = (row['planning_revision'] as num?)?.toInt() ?? 0,
      resultRevision = (row['result_revision'] as num?)?.toInt() ?? 0,
      archiveRevision = (row['archive_revision'] as num?)?.toInt() ?? 0,
      archivedAt = row['archived_at'] == null
          ? null
          : DateTime.parse(row['archived_at'] as String),
      deleteBlockReason = row['delete_block_reason'] as String?;
  final String id, templateId, name, status;
  final String? executionId, note;
  final int version, revision, resultRevision;
  final DateTime date, createdAt;
  final DateTime? archivedAt;
  final int archiveRevision;
  final String? deleteBlockReason;
  bool get archived => archivedAt != null;
  String? get deletionExplanation =>
      executionId != null ||
          resultRevision > 0 ||
          deleteBlockReason == 'results'
      ? 'Tiene una ejecución o resultados. Puedes archivarla.'
      : switch (deleteBlockReason) {
          'garmin' => 'Garmin no tiene la retirada confirmada o conserva operaciones pendientes. Puedes archivarla.',
          'references' => 'Conserva conversaciones, vídeos u otras referencias. Puedes archivarla.',
          null => status == 'cancelled' ? null : 'Retira primero la pauta.',
          _ => 'Actualiza la planificación antes de continuar.',
        };
  String get statusLabel => switch (status) {
    'planned' => 'Pendiente',
    'in_progress' => 'En curso',
    'completed' => 'Completada',
    'abandoned' => 'Abandonada',
    'skipped' => 'Omitida',
    'cancelled' => 'Retirada',
    _ => 'Estado desconocido',
  };
}
