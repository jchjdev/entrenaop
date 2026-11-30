import 'dart:convert';

import 'package:entrenaop/features/physical_assessment/domain/catalogs/fas_periodic_2027_reference.dart';
import 'package:flutter/services.dart';

Future<FasPeriodic2027Reference> loadFasPeriodicReferenceAsset() async {
  final raw = await rootBundle.loadString(FasPeriodic2027Reference.assetPath);
  return FasPeriodic2027Reference.fromJson(
    jsonDecode(raw) as Map<String, dynamic>,
  );
}
