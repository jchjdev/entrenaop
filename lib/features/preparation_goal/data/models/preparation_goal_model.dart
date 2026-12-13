import 'package:entrenaop/features/preparation_goal/domain/entities/preparation_goal.dart';
import 'package:entrenaop/features/preparation_goal/domain/entities/preparation_program.dart';

class PreparationGoalModel {
  const PreparationGoalModel._();

  static PreparationGoal fromJson(
    Map<String, dynamic> json, {
    String Function(String)? resolveCoverUrl,
  }) {
    final targetDate = json['target_date'] as String?;
    final programJson = Map<String, dynamic>.from(
      json['preparation_programs'] as Map,
    );
    return PreparationGoal(
      id: json['id'] as String,
      program: PreparationProgramModel.fromJson(
        programJson,
        resolveCoverUrl: resolveCoverUrl,
      ),
      targetDate: targetDate == null ? null : DateTime.parse(targetDate),
    );
  }

  static Map<String, dynamic> toJson(
    PreparationGoal goal, {
    required String userId,
  }) {
    return {
      'user_id': userId,
      'program_id': goal.programId,
      'target_date': goal.targetDate?.toIso8601String().split('T').first,
    };
  }
}

class PreparationProgramModel {
  const PreparationProgramModel._();

  static PreparationProgram fromJson(
    Map<String, dynamic> json, {
    String Function(String)? resolveCoverUrl,
  }) => PreparationProgram(
    id: json['id'] as String,
    name: json['name'] as String,
    kind: switch (json['kind'] as String) {
      'access' => PreparationProgramKind.access,
      'internal_assessment' => PreparationProgramKind.internalAssessment,
      final value => throw FormatException(
        'Tipo de preparación desconocido: $value',
      ),
    },
    currentAssessmentCatalogVersion: _currentCatalogVersion(json),
    cover: _cover(json['preparation_program_covers'], resolveCoverUrl),
  );

  static PreparationProgramCover? _cover(
    dynamic value,
    String Function(String)? resolveUrl,
  ) {
    if (resolveUrl == null || value == null) return null;
    if (value is List) value = value.isEmpty ? null : value.first;
    if (value is! Map) return null;
    final card = value['card_image_path'];
    final header = value['header_image_path'];
    if (card is! String || card.isEmpty) return null;
    final cardUrl = resolveUrl(card);
    return PreparationProgramCover(
      cardUrl: cardUrl,
      headerUrl: header is String && header.isNotEmpty
          ? resolveUrl(header)
          : cardUrl,
      focalX: (value['focal_x'] as num?)?.toDouble() ?? 0.5,
      focalY: (value['focal_y'] as num?)?.toDouble() ?? 0.5,
      headerFocalX: (value['header_focal_x'] as num?)?.toDouble(),
      headerFocalY: (value['header_focal_y'] as num?)?.toDouble(),
    );
  }

  static String? _currentCatalogVersion(Map<String, dynamic> json) {
    final catalogs = json['preparation_program_catalogs'];
    if (catalogs is! List) return null;
    for (final value in catalogs) {
      final catalog = Map<String, dynamic>.from(value as Map);
      if (catalog['is_current'] == true) {
        return catalog['catalog_version'] as String;
      }
    }
    return null;
  }
}
