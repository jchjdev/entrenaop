import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trainer_access/data/trainer_image_signer.dart';

void main() {
  const pupil = '10000000-0000-4000-8000-000000000001';
  const snapshot = 'coach/snapshot.jpg';
  const copy = 'history/10000000-0000-4000-8000-000000000002.jpg';
  const live = 'coach/current.jpg';
  const forbidden = 'stranger/other.jpg';

  test('la firma conserva la ruta de cada serie y consulta solo las fotos que faltan', () async {
    var lookups = 0;
    final client = SupabaseClient(
      'https://history.example.invalid',
      'fixture',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        Object data;
        if (request.url.path == '/auth/v1/token') {
          final payload = base64Url
              .encode(
                utf8.encode(jsonEncode({'sub': pupil, 'exp': 4102444800})),
              )
              .replaceAll('=', '');
          data = {
            'access_token': 'eyJhbGciOiJIUzI1NiJ9.$payload.fixture',
            'refresh_token': 'fixture',
            'token_type': 'bearer',
            'expires_in': 3600,
            'user': {
              'id': pupil,
              'aud': 'authenticated',
              'role': 'authenticated',
              'app_metadata': {},
              'user_metadata': {},
              'created_at': '2026-10-21T00:00:00Z',
            },
          };
        } else if (request.url.path.endsWith(
          '/rpc/resolve_trainer_history_images',
        )) {
          expect(
            jsonDecode(request.body)['p_paths'],
            lookups == 0 ? [snapshot, forbidden] : [snapshot],
          );
          lookups++;
          data = {snapshot: copy};
        } else if (request.url.path.endsWith('/$live')) {
          data = {
            'signedURL':
                '/object/sign/trainer-exercise-images/$live?token=fixture',
          };
        } else if (request.url.path.endsWith('/$snapshot')) {
          return http.Response(
            jsonEncode({
              'statusCode': '404',
              'error': 'not_found',
              'message': 'Object not found',
            }),
            404,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        } else {
          expect(
            request.url.path,
            '/storage/v1/object/sign/trainer-exercise-images',
          );
          final paths = jsonDecode(request.body)['paths'] as List;
          data = [
            for (final path in paths)
              {
                'path': path,
                if (path == live || path == copy)
                  'signedURL':
                      '/object/sign/trainer-exercise-images/$path?token=fixture'
                else
                  'error': 'Object not found',
              },
          ];
        }
        return http.Response(
          jsonEncode(data),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      }),
    );
    addTearDown(client.dispose);
    await expectLater(
      signTrainerImages(client, [snapshot], 900),
      throwsStateError,
    );
    await client.auth.signInWithPassword(
      email: 'fixture@example.invalid',
      password: 'fixture',
    );
    final current = await signTrainerImage(client, live, 900);
    expect(current, contains(live));
    expect(lookups, 0);
    final urls = await signTrainerImages(client, [
      live,
      snapshot,
      forbidden,
    ], 900);
    expect(lookups, 1);
    expect(urls[live], contains(live));
    expect(urls[snapshot], contains(copy));
    expect(urls.containsKey(copy), isFalse);
    expect(urls.containsKey(forbidden), isFalse);
    final single = await signTrainerImage(client, snapshot, 900);
    expect(single, contains(copy));
    expect(lookups, 2);
  });
}
