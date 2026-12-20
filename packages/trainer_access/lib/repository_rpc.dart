import 'package:supabase_flutter/supabase_flutter.dart';

import 'authenticated_rpc.dart';
import 'repository_failure.dart';

RepositoryFailureKind repositoryFailureKind(String? code) => switch (code) {
  '22023' => RepositoryFailureKind.invalidInput,
  '22P02' => RepositoryFailureKind.invalidFormat,
  '23503' => RepositoryFailureKind.missingReference,
  '42501' => RepositoryFailureKind.forbidden,
  '40001' => RepositoryFailureKind.conflict,
  '23514' => RepositoryFailureKind.constraint,
  '23505' => RepositoryFailureKind.duplicate,
  'P0002' => RepositoryFailureKind.notFound,
  _ => RepositoryFailureKind.other,
};

Future<T> mapRepositoryFailures<T>(Future<T> Function() operation) async {
  try {
    return await operation();
  } on PostgrestException catch (error) {
    throw RepositoryFailure(repositoryFailureKind(error.code), error.message);
  }
}

Future<dynamic> repositoryTrainerRpc(
  SupabaseClient client,
  String owner,
  String name, {
  Map<String, dynamic>? params,
}) => mapRepositoryFailures(
  () => authenticatedTrainerRpc(client, owner, name, params: params),
);

Future<dynamic> repositoryRpc(
  SupabaseClient client,
  String name, {
  Map<String, dynamic>? params,
}) => mapRepositoryFailures(() => client.rpc(name, params: params));
