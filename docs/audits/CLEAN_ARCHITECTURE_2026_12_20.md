# Auditoría transversal de Clean Architecture · 20/12/2026

## Alcance y criterio

Se revisan la aplicación del deportista, ADMIN, Trainer, los seis paquetes Dart
compartidos, la web de lanzamiento y las fronteras de las funciones de Supabase.
Punto de partida Git: `9c96b441`. El criterio permanente es ARCH-001,
confirmado el 03/10/2026. Se conservan las reglas deportivas y comerciales,
los contratos de servidor y el comportamiento de los usuarios existentes.

La inspección de dependencias abarca 846 archivos Dart de las aplicaciones y
paquetes, incluidos 175 archivos de dominio y núcleos puros, 36 de aplicación y
294 archivos de presentación reconocidos por la organización de las apps.
La revisión de servidor comprende su organización, adaptadores y pruebas
existentes. El historial contiene 346 migraciones SQL y 15 funciones con
entrada TypeScript; esta auditoría no sustituye una revisión de seguridad
individual de cada política RLS o una prueba de integración contra producción.

## Hallazgos y resolución

| Área | Hallazgo | Resolución |
| --- | --- | --- |
| Deportista | La presentación resolvía algunos adaptadores concretos, cargaba recursos de FAS y carrera desde datos y trataba errores PostgREST. | Puertos, cargas inyectadas, composición por identidad y errores de evaluación tipados. Se conservan revisión de baremos, consulta invitada e historial. |
| ADMIN | Login acoplado al cliente, interfaces junto a adaptadores y errores SQL interpretados en pantallas de edición y contratación. | Inyección del inicio de sesión, contratos de aplicación separados y traducción de rechazos en los adaptadores. |
| Trainer | Agenda, colores y contratación contenían implementaciones de Supabase en presentación; otros repositorios mezclaban contratos y adaptadores. | Puertos de agenda y contratación, separación de contratos de catálogo, planificación, entrenamientos, grupos, revisiones y recursos; composición en el punto de entrada. |
| Paquetes compartidos | Algunas entidades y puertos profesionales y del editor arrastraban Flutter o Supabase indirectamente. | Contratos profesionales en `trainer_access/application`; contratos puros de composición, borrador guiado e imagen en `workout_core`. Los antiguos puntos de importación reexportan los tipos para preservar compatibilidad. |
| Operaciones remotas | Diversos flujos interpretaban códigos PostgREST en presentación. | Rechazos tipados por significado. Los errores de transporte conservan su semántica y los conflictos del editor conservan sus excepciones, sus revisiones y sus claves de operación. |

El acceso a vídeos de técnica conserva una instancia por cuenta y ejecución.
Se descartan respuestas tardías de otro contexto, incluida una confirmación
de compartición o comprobación de vídeo. Las cargas del ejemplo de carrera se
inyectan y se solicitan una vez por instancia de la pantalla.

## Reutilización y mantenibilidad

- `workout_core` contiene las entidades, validación, codecs y reglas compartidas
  de entrenamiento y composición. Las tres aplicaciones lo consumen sin
  importarse mutuamente. La web genera su calculadora TGCF desde el motor Dart.
- `workout_editor_ui` contiene los creadores y componentes de edición comunes.
  Cada aplicación conecta sus propios repositorios y permisos. Los contratos
  puros extraídos al núcleo pueden utilizarse sin importar un widget.
- `trainer_access` contiene los contratos de vínculos, mensajes, agenda,
  seguridad, directorio y otros recursos profesionales, con sus adaptadores
  compartidos. Cada operación sigue ligada a la identidad esperada.
- `entrena_ui` comparte tema, conversación y controles visuales comunes.
  `device_activity_core` contiene los contratos puros de actividades y
  `device_health` sus adaptadores de salud nativos.
- Las funciones de RevenueCat usan un único manejador para sincronización y
  webhook. Trainer comparte los contratos y adaptadores de Stripe, y la
  gestión de medios tiene sus servicios de servidor comunes. La web comercial
  mantiene su repositorio independiente, con precios de Trainer identificados
  como propuesta provisional en el simulador.

Los contratos de aplicación que devuelven un controlador de reproducción
o una fuente de vídeo son fronteras técnicas de interfaz. No forman parte
del núcleo deportivo. Se mantienen los módulos antiguos de entrada con
reexportaciones y los formateadores de error que todavía traducen excepciones
de adaptadores anteriores; no se necesita duplicar repositorios para retirar
esa compatibilidad en un cambio futuro. Las proyecciones de lectura que ya
tenían decodificadores puros conservan el formato y su compatibilidad.

## Control permanente

`test/architecture/domain_dependencies_test.dart` comprueba:

1. Los imports y exports de dominio y aplicación hacia infraestructura,
   persistencia y presentación.
2. Los imports directos de Supabase y de adaptadores desde las pantallas.
3. Las dependencias transitivas del dominio a Flutter y Supabase, siguiendo
   los archivos de los paquetes y aplicaciones locales.
4. La independencia de las tres aplicaciones entre sí.

La prueba de `RepositoryFailure` cubre los códigos de rechazo y que una
operación fallida por transporte no se convierta en un rechazo definitivo.
La prueba de vídeos de técnica verifica que una respuesta de un repositorio
anterior no restituya el acceso en el nuevo contexto.

## Verificación

| Suite | Correctas | Omitidas |
| --- | ---: | ---: |
| Deportista, incluidos los cuatro controles de arquitectura | 2.022 | 1 |
| ADMIN | 419 | 2 |
| Trainer | 472 | 0 |
| `trainer_access` | 28 | 0 |
| `workout_editor_ui` | 262 | 0 |
| `entrena_ui` | 67 | 0 |
| `device_activity_core` | 56 | 0 |
| `device_health` | 16 | 0 |
| Funciones de Supabase (Node) | 410 | 0 |
| Calculadora de la web | 3 | 0 |
| **Total** | **3.755** | **3** |

Las baterías finales no tienen fallos. Las tres omisiones corresponden a
casos ya omitidos en las suites. `flutter analyze --no-pub` termina sin
incidencias en la raíz, ADMIN y Trainer; también en los paquetes afectados
`trainer_access` y `workout_editor_ui`. Se comprueba el diff y se conservan
las versiones acordadas de las aplicaciones.

### Compilaciones de desarrollo

Revisión de código `29c238e2` publicada en main y actualizada también en el
Mac mini:

- Android: APK Debug Dev 1.52.2 (127), firmado para depuración, instalado
  correctamente por reemplazo en el dispositivo conectado. La actividad
  principal arrancó y el proceso quedó activo.
- iOS: Flutter 3.47.5 y Xcode 27.0 compilaron 1.52.2 (127), instalada y
  arrancada en el simulador iOS 27 del Mac. El Mac conserva los cambios
  locales de esquemas y metadatos de Xcode que ya tenía antes del pull.
  El iPhone físico figura como no disponible para esta comprobación.
- ADMIN y Trainer: compilaciones web release Dev correctas en el equipo
  local, con la revisión de código indicada.
- El flujo de publicación ADMIN Dev de GitHub falló en la comprobación
  inicial de conexión FTPS, antes de compilar; los tres reintentos de
  conexión expiraron. El análisis y las pruebas locales sí están completos.
  La publicación automática de Trainer seguía en curso al finalizar las
  comprobaciones locales.
- Android emite un aviso de compatibilidad futura de Kotlin por el plugin
  Firebase existente. La compilación actual termina correctamente.

## Límites

La comprobación automatizada cubre los recorridos y contratos existentes;
no garantiza todos los estados posibles de los dispositivos físicos o de
proveedores externos. No se realizan nuevas migraciones, cambios en producción,
actualizaciones de dependencias ni publicaciones móviles. Se conserva la
versión de las aplicaciones para la siguiente entrega agrupada.
