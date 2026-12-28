import 'package:supabase_flutter/supabase_flutter.dart';

import '../authenticated_rpc.dart';

/// El catálogo utiliza la firma individual de Storage. Los listados y las
/// ejecuciones usan la firma múltiple incluso cuando el lote tiene una foto.
Future<String?> signTrainerImage(
  SupabaseClient client,
  String path,
  int seconds,
) async => (await _signImages(client, [path], seconds, single: true))[path];

/// Conserva como clave la ruta de la sesión, incluso tras retirar al autor.
/// Solo consulta las copias cuando Storage no ha firmado todas las originales.
Future<Map<String, String>> signTrainerImages(
  SupabaseClient client,
  List<String> paths,
  int seconds,
) => _signImages(client, paths, seconds, single: false);

Future<Map<String, String>> _signImages(
  SupabaseClient client,
  List<String> paths,
  int seconds, {
  required bool single,
}) async {
  final actor = client.auth.currentUser?.id;
  final bucket = client.storage.from('trainer-exercise-images');
  final signed = <String, String>{};
  void checkSession() {
    if (actor == null || client.auth.currentUser?.id != actor) {
      throw StateError('La cuenta ha cambiado.');
    }
  }

  for (var start = 0; start < paths.length; start += 100) {
    checkSession();
    final end = start + 100 > paths.length ? paths.length : start + 100;
    final batch = paths.sublist(start, end);
    if (single) {
      try {
        signed[batch.first] = await bucket.createSignedUrl(
          batch.first,
          seconds,
        );
      } on StorageException catch (error) {
        if (error.statusCode != '400' && error.statusCode != '404') rethrow;
      }
    } else {
      final results = await bucket.createSignedUrlsResult(batch, seconds);
      for (final result in results.whereType<SignedUrlSuccess>()) {
        signed[result.path] = result.signedUrl;
      }
    }
    checkSession();
    final missing = batch.where((path) => !signed.containsKey(path)).toSet();
    if (missing.isEmpty) continue;
    try {
      final aliases = await authenticatedTrainerRpc(
        client,
        actor!,
        'resolve_trainer_history_images',
        params: {'p_paths': missing.toList()},
      );
      if (aliases is! Map) continue;
      final originals = <String, String>{
        for (final path in missing)
          if (aliases[path] case final String copy
              when copy.startsWith('history/'))
            copy: path,
      };
      if (originals.isEmpty) continue;
      final archived = await bucket.createSignedUrlsResult(
        originals.keys.toList(),
        seconds,
      );
      for (final result in archived.whereType<SignedUrlSuccess>()) {
        final original = originals[result.path];
        if (original != null) signed[original] = result.signedUrl;
      }
    } on PostgrestException {
      // Durante una actualización parcial siguen disponibles las demás fotos.
    } on StorageException {
      // La ausencia de una miniatura no oculta las series de la sesión.
    }
    checkSession();
  }
  return signed;
}
