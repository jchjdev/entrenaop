import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:entrenaop/features/physical_assessment/domain/catalogs/fas_periodic_2027_reference.dart';
import 'package:entrenaop/features/physical_assessment/domain/entities/physical_assessment.dart';
import 'package:entrenaop/features/physical_assessment/domain/services/fas_air_level_targets.dart';
import 'package:entrenaop/features/physical_assessment/presentation/utils/mark_input_parser.dart';

void main() {
  globalContext['createEntrenaopTgcf'] = _createCalculator.toJS;
}

JSFunction _createCalculator(String referenceJson) {
  final reference = FasPeriodic2027Reference.fromJson(
    jsonDecode(referenceJson) as Map<String, dynamic>,
  );

  return ((int age, String column, String marksJson, String objective) {
    final category = AssessmentCategory.values.byName(column);
    final marks = jsonDecode(marksJson) as Map<String, dynamic>;
    final scales = reference.scoreScalesFor(category: category, age: age);
    final airLevel = switch (objective) {
      'a' || 'b' || 'c' || 'd' => FasAirLevel.values.byName(objective),
      _ => null,
    };
    final airMarks = airLevel == null
        ? null
        : const FasAirLevelTargets().marksFor(
            level: airLevel,
            age: age,
            scales: scales,
          );
    final tests = <String, Object>{};
    for (final scale in scales) {
      final id = scale.testId;
      final minimum = reference.passMarkFor(
        testId: id,
        category: category,
        age: age,
      )!;
      final target = switch (objective) {
        'minimum' => minimum.threshold,
        'maximum' => reference.maximumScoreMarkFor(
          testId: id,
          category: category,
          age: age,
        ),
        _ => airMarks?[id],
      };
      final input = marks[id] as String;
      final mark = target ?? _parseMark(id, input);
      final result = mark == null
          ? null
          : reference.scoreFor(
              testId: id,
              category: category,
              age: age,
              mark: mark,
            );
      tests[id] = {
        'minimum': _formatMark(id, minimum.threshold),
        'target': target == null ? null : _formatMark(id, target),
        'entered': result != null,
        'invalid': result == null && input.trim().isNotEmpty,
        'points': result?.points,
      };
    }
    return jsonEncode({
      'tests': tests,
      'minimumPoints': reference.minimumPointsPerTest,
      'airUnavailable': airLevel != null && airMarks == null,
      'airUndefinedAge': age == FasAirLevelTargets.undefinedAge,
    });
  }).toJS;
}

int? _parseMark(String id, String input) => switch (id) {
  'upper_body_push_ups_2_min' => parseRepetitions(input),
  'abdominal_plank' => parseWholeSecondsDuration(_clockInput(input)),
  'run_2000_m' => parseClockToMilliseconds(_clockInput(input)),
  'agility_speed_circuit' => parseFasAgilityMilliseconds(input),
  _ => null,
};

String _clockInput(String input) {
  final value = input.trim();
  if (!RegExp(r'^\d{3,4}$').hasMatch(value)) return value;
  final split = value.length - 2;
  return '${value.substring(0, split)}:${value.substring(split)}';
}

String _formatMark(String id, int mark) {
  if (id == 'upper_body_push_ups_2_min') return '$mark';
  if (id == 'agility_speed_circuit') {
    return (mark / 1000).toStringAsFixed(1).replaceAll('.', ',');
  }
  final seconds = mark ~/ 1000;
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}
