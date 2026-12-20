import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trainer_access/repository_failure.dart';
import 'package:trainer_access/repository_rpc.dart';

void main() {
  test('traduce los rechazos del servidor sin perder su significado', () async {
    const cases = {
      '22023': RepositoryFailureKind.invalidInput,
      '22P02': RepositoryFailureKind.invalidFormat,
      '23503': RepositoryFailureKind.missingReference,
      '42501': RepositoryFailureKind.forbidden,
      '40001': RepositoryFailureKind.conflict,
      '23514': RepositoryFailureKind.constraint,
      '23505': RepositoryFailureKind.duplicate,
      'P0002': RepositoryFailureKind.notFound,
      'unknown': RepositoryFailureKind.other,
    };
    for (final entry in cases.entries) {
      await expectLater(
        mapRepositoryFailures<void>(
          () async => throw PostgrestException(
            code: entry.key,
            message: 'Rechazo del servidor',
          ),
        ),
        throwsA(
          isA<RepositoryFailure>()
              .having((error) => error.kind, 'tipo', entry.value)
              .having(
                (error) => error.message,
                'mensaje',
                'Rechazo del servidor',
              ),
        ),
      );
    }
  });

  test('conserva los errores de transporte para decidir reintentos', () async {
    final failure = StateError('La cuenta ha cambiado.');
    await expectLater(
      mapRepositoryFailures<void>(() async => throw failure),
      throwsA(same(failure)),
    );
    expect(await mapRepositoryFailures(() async => 42), 42);
  });
}
