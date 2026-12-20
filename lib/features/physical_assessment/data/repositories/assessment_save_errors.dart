import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/repositories/assessment_save_failure.dart';

Future<T> mapAssessmentSaveErrors<T>(Future<T> Function() operation) async {
  try {
    return await operation();
  } on PostgrestException catch (error) {
    switch (error.details) {
      case 'builtin_reference_changed':
        throw AssessmentSaveFailure.referenceChanged;
      case 'fas_score_indeterminate':
        throw AssessmentSaveFailure.indeterminateScore;
      default:
        rethrow;
    }
  }
}
