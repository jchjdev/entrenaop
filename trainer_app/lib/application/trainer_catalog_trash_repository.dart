enum TrainerCatalogKind {
  session('sesión', '/workouts'),
  program('programa', '/programs'),
  exercise('ejercicio', '/exercises');

  const TrainerCatalogKind(this.label, this.libraryPath);
  final String label;
  final String libraryPath;
}

class TrainerCatalogTrashEntry {
  const TrainerCatalogTrashEntry({
    required this.id,
    required this.name,
    required this.kind,
    required this.trashedAt,
    this.revision,
    this.blockedReason,
  });
  TrainerCatalogTrashEntry.fromJson(Map<String, dynamic> row)
    : id = row['id'] as String,
      name = row['name'] as String,
      kind = TrainerCatalogKind.values.byName(row['kind'] as String),
      trashedAt = DateTime.parse(row['trashed_at'] as String),
      revision = row['revision'] as int?,
      blockedReason = row['delete_block_reason'] as String?;

  final String id, name;
  final TrainerCatalogKind kind;
  final DateTime trashedAt;
  final int? revision;
  final String? blockedReason;
}

abstract class TrainerCatalogTrashRepository {
  Object get ownerKey;
  Future<List<TrainerCatalogTrashEntry>> list(
    TrainerCatalogKind kind, {
    TrainerCatalogTrashEntry? before,
  });
  Future<void> trash(String operationId, TrainerCatalogKind kind, String id);
  Future<void> restore(String operationId, TrainerCatalogTrashEntry entry);
  Future<void> purge(String operationId, TrainerCatalogTrashEntry entry);
}
