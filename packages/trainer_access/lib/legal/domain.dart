/// La misma cuenta usa las mismas condiciones en las dos aplicaciones.
/// Cualquier cambio en las condiciones requiere una nueva versión en el servidor.
const termsVersion = 'pruebas-2026-12-28-v1';

abstract interface class TermsRepository {
  Future<DateTime?> acceptedAt();
  Future<DateTime> accept();
}
