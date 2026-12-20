abstract interface class AdminBuiltinProgramRepository {
  static bool supports(String id) =>
      id == 'armed_forces_troop_entry' || id == 'fas_periodic_assessment';
  Future<AdminBuiltinProgramData> load(String programId);
}

class AdminBuiltinProgramData {
  const AdminBuiltinProgramData({
    required this.programId,
    required this.version,
    required this.name,
    required this.sourceUrl,
    required this.effectiveFrom,
    required this.standards,
    required this.objectives,
  });
  final String programId, version, name, sourceUrl, effectiveFrom;
  final List<AdminBuiltinStandard> standards;
  final List<Map<String, dynamic>> objectives;
  bool get isFas => programId == 'fas_periodic_assessment';
}

class AdminBuiltinStandard {
  const AdminBuiltinStandard({
    required this.testId,
    required this.name,
    required this.unit,
    required this.direction,
    required this.category,
    required this.group,
    required this.threshold,
  });
  final String testId, name, unit, direction, category, group;
  final int threshold;

  factory AdminBuiltinStandard.fromJson(
    Map<String, dynamic> row, {
    required bool fas,
  }) {
    final test = Map<String, dynamic>.from(
      row['physical_test_definitions'] as Map,
    );
    final unit = test['unit'] as String;
    final direction = test['better_direction'] as String;
    if (!['milliseconds', 'repetitions'].contains(unit) ||
        !['higher', 'lower'].contains(direction)) {
      throw const FormatException(
        'Unidad o dirección de catálogo no compatible.',
      );
    }
    return AdminBuiltinStandard(
      testId: row['test_id'] as String,
      name: test['name'] as String,
      unit: unit,
      direction: direction,
      category: row['category'] as String,
      group: row[fas ? 'age_band' : 'milestone'] as String,
      threshold: (row['threshold'] as num).toInt(),
    );
  }

  String get formattedThreshold {
    if (unit == 'repetitions') return '$threshold repeticiones';
    // Los catálogos históricos guardan milisegundos, no segundos decimales.
    final minutes = threshold ~/ 60000;
    final seconds = (threshold ~/ 1000) % 60;
    final millis = threshold % 1000;
    final fraction = millis == 0
        ? ''
        : '.${millis.toString().padLeft(3, '0').replaceFirst(RegExp(r'0+$'), '')}';
    if (minutes == 0) return '$seconds$fraction s';
    return '$minutes:${seconds.toString().padLeft(2, '0')}$fraction min';
  }
}
