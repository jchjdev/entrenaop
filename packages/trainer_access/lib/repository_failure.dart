/// Rechazo explícito de una operación por el servicio de persistencia.
/// Los fallos de transporte conservan su propio tipo y permiten el reintento.
enum RepositoryFailureKind {
  invalidInput,
  invalidFormat,
  missingReference,
  forbidden,
  conflict,
  constraint,
  duplicate,
  notFound,
  other,
}

class RepositoryFailure implements Exception {
  const RepositoryFailure(this.kind, this.message);

  final RepositoryFailureKind kind;
  final String message;

  @override
  String toString() => message;
}
