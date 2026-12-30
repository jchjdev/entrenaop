# Evidencias de lanzamiento · 30/12/2026

Complemento de la [revisión de Hostinger](security-2026-12-30.md).
Base local y remota de main al revisar el código: `d2218f73`. La revisión
de servicios se limita al código, las migraciones y pruebas locales.
La evidencia externa procede de peticiones públicas sin iniciar sesión.

## Web y Hostinger

Las peticiones GET a las cuatro raíces por HTTP devolvieron 301 al mismo
host por HTTPS. Se consultó cada destino HTTPS por separado, con validación
normal de certificado y sin enviar cookies. Los resultados corresponden a
la respuesta observada desde esta red y a estas rutas concretas.

| GET por HTTPS | Resultado | Protección observada |
| --- | --- | --- |
| Dominio raíz, `/privacy/`, `/privacidad-app/`, `/soporte/` y portada de www | 200 | CSP limitada a `upgrade-insecure-requests`. Faltaban HSTS, nosniff, protección de marcos, Referrer-Policy y Permissions-Policy en estas respuestas. |
| Portadas de Admin y Trainer | 200 | HSTS de un año, nosniff, DENY, CSP con frame-ancestors none, no-referrer, restricciones de permisos, noindex y no-store. La CSP admite HTTPS en general para conexiones y medios. |

**Cuenta.** La tercera etapa del registro de hPanel acredita que Javier
activó el MFA de Hostinger. Javier confirma la verificación en dos pasos de
Google y reconoce las sesiones. Queda por contrastar la recuperación.

**Publicación.** Tras el traslado y la purga registrados en hPanel,
se comprobaron las cuatro rutas exactas con HEAD y GET desde curl sin
cookies, parámetros ni redirecciones automáticas. Las ocho respuestas
fueron 404. La comprobación cubre el punto de acceso observado. Queda
pendiente revisar en privado el contenido de los paquetes y el historial de
accesos disponible para estimar la exposición anterior.

**P1 · Cabeceras.** Se probó la política local y se cotejaron las CSP de los
dos portales con sus plantillas. La [quinta etapa](security-2026-12-30.md#quinta-etapa--acceso-y-aislamiento-por-dominio)
recoge los límites de la simulación y el plan de reversión. Repetir GET en
las mismas rutas tras cualquier publicación autorizada.
La [guía CSP de MDN](https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/CSP)
describe la restricción de orígenes y la evaluación previa por informes.

## Revisión local de las aplicaciones y del servidor

| Área | Control observado | Comprobación pendiente antes del lanzamiento |
| --- | --- | --- |
| Deportista, Admin y Trainer | Los tres arranques usan configuración validada y clave publicable. Trainer gestiona explícitamente el retorno de sesión. Las pruebas de arquitectura comprueban dependencias del dominio y acceso desde pantallas. | **P0.** En Dev verificar recuperación, cambio de cuenta, cierre de sesión y retirada de permisos con dos cuentas de prueba. Verificar que se descartan los datos de la cuenta anterior al reabrir cada cliente. |
| Supabase y permisos | En la migración de contratos Trainer del 28/12, las tres tablas privadas tienen RLS y revocaciones. La función contract_actor exige titular, estado de seguridad Trainer y sesión AAL2 vigente vinculada al usuario. | **P0.** Contrastar historial, permisos efectivos y políticas con Dev y repetir las pruebas SQL transaccionales de relaciones, vídeo y derechos Pro. Incluir intentos de lectura cruzada con datos sintéticos, sesión revocada y preparador dado de baja. |
| Edge Functions | En config.toml hay 14 entradas con verify_jwt desactivado. Las funciones revisadas aplican controles propios según el origen de la petición. | **P0.** Cotejar cada entrada con la versión desplegada y registrar por operación qué identidad, secreto o ticket exige y qué acción rechaza. Verificar los trabajos programados y callbacks por separado. |
| Pagos | RevenueCat valida identidad en sincronización y comprueba el secreto, aplicación y entorno del webhook. Trainer valida el aviso de Stripe Sandbox y consulta Auth para las operaciones del usuario. | **P1 antes de cobrar.** Repetir en dispositivo la aceptación de Apple tras la retirada del producto antiguo, con cuenta ordinaria y acreditada. Comprobar la conciliación de recibos históricos, renovaciones y bajas en pruebas. [Decisión del 22/12](../DECISIONS.md) y [aceptación comercial](../PRO_LAUNCH.md). |
| Garmin | OAuth usa PKCE y state. La recepción de actividades valida un secreto, limita el cuerpo y el lote y cifra el callback antes de encolarlo. | **P1.** Comprobar en Dev que los registros de acceso y errores excluyen las rutas y consultas sensibles. Verificar desconexión y descarte de trabajos pendientes con datos sintéticos. |
| Bunny | La función de vídeo comprueba Auth y usuario esperado, busca un activo registrado, consulta permisos mediante RPC y exige estado listo, host y biblioteca del entorno antes de emitir una URL de 15 minutos. | **P0 para medios privados.** Contrastar la configuración de entrega con una muestra sintética, su caducidad y el cese de nuevas autorizaciones tras la baja. Comprobar también la caché en el dispositivo compartido. |

La [guía de RLS de Supabase](https://supabase.com/docs/guides/database/postgres/row-level-security)
sirve de referencia para contrastar privilegios y políticas. La muestra SQL
revisada no permite extrapolar el resultado a todas las tablas y funciones.

## Pruebas ejecutadas

En cada aplicación se ejecutó `flutter test --no-pub` con las selecciones
indicadas. Desde la raíz se ejecutó `node --test supabase/functions/tests/*.ts`.

| Entorno | Selección | Correctas |
| --- | --- | ---: |
| Deportista | Dependencias del dominio, auth, autorización de vídeo, acceso Pro y conexión Garmin | 100 |
| Admin | auth, trainer_access y pro_access | 41 |
| Trainer | trainer_security_page, trainer_account_access y authenticated_rpc | 25 |
| Node 24 | Pruebas TypeScript de funciones, incluidas las simulaciones de Stripe, RevenueCat, Garmin y vídeo | 445 |

Las 611 pruebas acreditan el comportamiento local cubierto. Quedan pendientes
las pruebas SQL contra Dev y la aceptación en los proveedores. La fase de
Hostinger sigue abierta. Se revisó hPanel y se contrastó la entrega a través
del CDN en la [sexta etapa](security-2026-12-30.md#sexta-etapa). La aplicación
del borrador y cualquier cambio en producción requieren autorización previa.
