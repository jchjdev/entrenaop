import 'package:entrenaop/features/physical_assessment/domain/entities/physical_assessment.dart';
import 'package:entrenaop/features/physical_assessment/domain/services/fas_periodic_score_calculator.dart';

enum FasAirLevel { a, b, c, d }

/// Objetivos del anexo E de la IG 60-28 (3.ª revisión, 09/11/2026).
class FasAirLevelTargets {
  const FasAirLevelTargets();

  // El BOE excluye agilidad a los 45, pero el anexo E solo indica <45 y >45.
  static const undefinedAge = 45;

  Map<String, int>? marksFor({
    required FasAirLevel level,
    required int age,
    required Iterable<FasPeriodicScoreScale> scales,
  }) {
    if (age == undefinedAge) return null;
    final withAgility = age < undefinedAge;
    final (minTotal, maxTotal, minPerTest, minAgility) = switch (level) {
      FasAirLevel.a => (
        withAgility ? 350 : 270,
        withAgility ? 400 : 300,
        86,
        86,
      ),
      FasAirLevel.b => (
        withAgility ? 311 : 234,
        withAgility ? 349 : 269,
        78,
        77,
      ),
      FasAirLevel.c => (
        withAgility ? 206 : 156,
        withAgility ? 310 : 233,
        52,
        50,
      ),
      FasAirLevel.d => (withAgility ? 80 : 60, withAgility ? 205 : 155, 20, 20),
    };
    if (scales.length != (withAgility ? 4 : 3)) return null;

    // Conserva una combinación por suma alcanzable. Remata en el total más
    // bajo del tramo que puede obtenerse con filas literales del baremo.
    var marksByTotal = <int, Map<String, int>>{0: const {}};
    for (final scale in scales) {
      final minimum = scale.testId == 'agility_speed_circuit'
          ? minAgility
          : minPerTest;
      final candidates = _leastDemandingMarks(scale, minimum);
      final next = <int, Map<String, int>>{};
      for (final partial in marksByTotal.entries) {
        for (final candidate in candidates.entries) {
          final total = partial.key + candidate.key;
          if (total > maxTotal) continue;
          next.putIfAbsent(
            total,
            () => {...partial.value, scale.testId: candidate.value},
          );
        }
      }
      if (next.isEmpty) return null;
      marksByTotal = next;
    }

    for (var total = minTotal; total <= maxTotal; total++) {
      if (marksByTotal[total] case final marks?) return marks;
    }
    return null;
  }

  Map<int, int> _leastDemandingMarks(FasPeriodicScoreScale scale, int minimum) {
    final marks = <int, int>{};
    for (final row in scale.thresholds) {
      if (row.points < minimum || row.mark % scale.markResolution != 0) {
        continue;
      }
      marks.update(
        row.points,
        (previous) => scale.betterDirection == BetterDirection.higher
            ? (row.mark < previous ? row.mark : previous)
            : (row.mark > previous ? row.mark : previous),
        ifAbsent: () => row.mark,
      );
    }
    final points = marks.keys.toList()..sort();
    return {for (final score in points) score: marks[score]!};
  }
}
