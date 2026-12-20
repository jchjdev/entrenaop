import 'dart:convert';

import '../application/initial_week_draft.dart';
export '../application/initial_week_draft.dart';

import 'package:flutter/services.dart';

/// Contenido deportivo en revisión. Nunca crea plantillas ni agenda oficial.
class InitialWeekDraftCatalog {
  const InitialWeekDraftCatalog._();

  static const assetPath = 'assets/programs/tropa/initial_week_draft_v1.json';

  static Future<InitialWeekDraft> load() async {
    final source = await rootBundle.loadString(assetPath);
    return InitialWeekDraft.fromJson(
      jsonDecode(source) as Map<String, dynamic>,
    );
  }
}
