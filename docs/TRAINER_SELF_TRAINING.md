# Planificación propia y nombre de perfil · 26/10/2026

## Crear y pautar desde el móvil

Cualquier preparador habilitado puede abrir «Preparador → Mis sesiones →
Crear sesión» con las comprobaciones profesionales vigentes. La pantalla
usa el editor del deportista para Carrera, Fuerza e Híbrido y carga los
ejercicios vigentes de EntrenaOP y de su biblioteca profesional. Guardar
crea una sesión privada profesional mediante `save_trainer_workout`. La
ficha enlaza con la asignación existente a un alumno y una fecha.

La biblioteca integra las sesiones guardadas en móvil y Trainer web. El
editor móvil protege los cambios al salir de la pantalla. Los trabajos sin
guardar se conservan mientras siga abierta la pantalla del editor móvil.

## Resultados propios de pautas externas · 03/11/2026

La pauta recibida de otro preparador ya figura realizada en «Para mí», pero su
inspector omitía el acceso al resultado. Se ofrece «Ver resultados» únicamente
cuando `has_result` lo acredita en el calendario del servidor. Navega mediante
`go_router` al detalle deportivo en solo lectura existente, con el cliente y
la cita seleccionados; conserva la pauta y las restricciones de edición.

El lector `shared_workout_result` y la disponibilidad de calendario distinguen
consulta propia y compartida. El titular no necesita compartirse consigo mismo:
la excepción solo aplica cuando propietario esperado y deportista coinciden,
tras validar identidad, acceso y sesión profesional MFA viva. No activa ni
cambia preferencias de consentimiento. Para los demás preparadores siguen
aplicándose sus permisos y consentimiento. La lista positiva excluye notas,
conversaciones y revisiones privadas del autor también en este recorrido.

El detalle propio se presenta como «Tu resultado». La consulta no permite marcar
revisado como otro entrenador, cambiar receta ni completar otra vez la sesión.
La migración `20261103171819` conserva fachadas y grants. Las regresiones cubren
el botón y su ruta, el rótulo propio, lectura sin consentimiento a terceros,
aislamiento de cuentas, sesión revocada/aal1 y la lectura compartida anterior.

Migración aplicada y cotejada solo en Dev. El contrato SQL pasa antes y después
del despliegue con ROLLBACK; asesores sin cambios respecto a los avisos previos.
Análisis Trainer limpio y sus 448 pruebas completas correctas. Trainer Dev
publica `0.2.3+5`, revisión `b1d99a11`: workflow correcto y manifiesto HTTPS,
versión del paquete y proyecto de desarrollo contrastados.
Con SQL Dev aplicado se abre la ruta existente del resultado con la sesión real
del titular en Chrome: se comprueban estado completado, totales y series reales,
incluidas las recortadas. No se suplanta la identidad del preparador autor.
Tras publicar se contrasta el recorrido desde «Para mí»: seleccionar la pauta
realizada → «Ver resultados» → «Tu resultado». El botón está visible en el
inspector, abre la cita correcta y el detalle conserva las mediciones del reloj.

## Decisión acordada

Javier pide «Para mí»: usar la misma cuenta profesional y de deportista para
asignarse sesiones y programas, realizarlos y revisar resultados, sin consumir
plaza ni alternar identidades. También confirma editar el nombre desde Perfil.

## Contrato

- Entrada propia en Trainer y acceso desde Alumnos. Reutiliza creadores,
  planificación, objetivos, notas, versiones, ejecutor, resultados e historial.
- La relación interna tiene `trainer_id=client_id`. Solo la crea
  `ensure_trainer_self_client` para `auth.uid()`, con propietario esperado, MFA
  y acceso profesional vigente. Es idempotente. Con acceso inactivo se recupera
  la identidad existente/historial, pero no se admiten asignaciones nuevas.
- No necesita invitación, no consume cupo comercial ni uno de los dos
  preparadores externos del deportista. No concede Pro ni cuotas personales.
- No se mezcla en la cartera comercial ni se termina/archiva como un cliente.
  Aparece como destino «Para mí» en asignaciones después de abrirla por primera vez.
- La cita sigue siendo `scheduled_workouts`, origen `coach`, con receta fijada
  y cuenta propia como deportista. Las dos agendas usan el mismo registro;
  la app actualizada distingue la autoasignación en Inicio/agenda.
- El calendario propio completo no exige compartirse consigo mismo. Otros
  preparadores siguen necesitando vínculo, MFA, acceso y consentimiento; no
  reciben resultados, conversaciones ni medios ajenos por consultar la agenda.
- No hay conversación ni avisos de autoplanificación. Los recordatorios optativos
  conservan su política. Formularios, pruebas y técnica son recursos reales de
  la misma cuenta: «Para mí» no simula los permisos de un segundo usuario.
- Conserva protecciones de retirada/archivo/borrado y consentimiento/sincronizador
  Garmin. Abrir la ficha no envía entrenamientos al fabricante.

## Consulta de otras semanas · 30/10/2026

«Para mí» muestra tanto las autoasignaciones como las pautas recibidas de otros
preparadores, con el autor y estado de cada una. Se reutiliza
`get_trainer_shared_calendar` con la identidad propia; no exige compartir el
calendario consigo mismo. Las pautas ajenas permiten consultar su receta y
conservan la protección frente a cambios o retirada desde Trainer.

La navegación de semanas queda fija sobre el calendario, incluso al desplazar
objetivos o tarjetas: anterior, siguiente, Hoy y selector de fecha. El calendario
consulta la semana civil elegida y conserva sus avisos de carga parcial y
paginación. La mejora se aplica también a la planificación de un alumno.

Análisis de Trainer limpio y sus 335 pruebas correctas. Tres regresiones cubren
la sesión futura de otro preparador en la ficha propia, la barra fija y el salto
de fecha. El contrato `supabase/tests/trainer_self_training.sql` añade lectura de
una pauta ajena en otra semana, consulta de su receta y rechazo de su retirada;
comprobado en Dev con ROLLBACK, sin nuevas migraciones ni datos persistentes.
Publicado automáticamente en Trainer Dev el 30/10/2026: revisión `0de94804`,
ejecución `41076417824` correcta en validación y despliegue. Comprobación HTTPS
posterior correcta: entorno y proyecto Dev, entrada activa, hash del JavaScript
`592c20f701de8f26b15727771d3a20305e8ab44b534b5c4f9a88de7df458cd48`,
cabeceras sin caché y MIME WebAssembly. La comprobación no sustituye la aceptación
humana de la ficha con la sesión real de Javier.

## Nombre editable

«Cambiar nombre» normaliza espacios y exige entre 1 y 100 caracteres, sin controles
ni saltos. El servidor solo actualiza `full_name` propio, su metadata de presentación
y el nombre visible de sus carteras. No acepta correo, rol, derechos ni otro
propietario; conserva el resto de metadata. `profile_private` separa el dominio
del perfil de las capacidades profesionales.

La petición fija propietario y token. Las respuestas tras cambiar de cuenta no
se aplican a otra identidad. El diálogo conserva el borrador tras un error y la
confirmación actualiza AuthCubit sin cerrar sesión ni sustituir permisos.

## Recorrido de prueba

1. Recargar Trainer y abrir «Para mí» en la barra lateral o en Alumnos. En una
   pantalla estrecha también está en Más. La primera apertura confirma la ficha
   propia; las siguientes recuperan la misma identidad y planificación.
2. Pautar una sesión desde la biblioteca o un programa con sus fechas. La ficha
   y la agenda general de Trainer muestran las mismas citas. El contador comercial
   mantiene las plazas ocupadas por alumnos externos.
3. Abrir la app del deportista con ese mismo usuario y consultar Inicio/agenda.
   Realizar la cita y cerrar su resultado; consultar Resultados en «Para mí».
   Es una planificación real: si la cuenta tiene activada sincronización automática
   de Garmin, las recetas compatibles siguen ese mismo circuito autorizado.
4. En la app actualizada, Perfil → Cambiar nombre → Guardar nombre. La cabecera
   refleja la confirmación y el nombre se conserva al volver a iniciar sesión.

La autoasignación permite probar contenido y ejecución sin otra cuenta. Para
ensayar invitaciones, conversación y aislamiento entre personas hacen falta
identidades distintas; esos límites se verifican también con los contratos SQL.

## Verificación y distribución

Migraciones `20261026060150` y `20261026060153` aplicadas en Supabase Dev;
231 versiones local/Dev coincidentes. Fachadas públicas invoker, sin privilegios
anónimos ni escritura directa de vínculos. Cero usuarios de ensayo persistentes.

- Análisis limpio en raíz, Trainer y ADMIN. Baterías completas: 1.369 pruebas
  raíz (una omisión previa), 247 Trainer y 316 ADMIN (dos omisiones previas).
- Trece contratos SQL sobre el esquema aplicado, todos con ROLLBACK: alta propia,
  nombre, acceso, varios preparadores/calendario, sesiones, programas, ejercicios
  privados, ficha, objetivos, avisos, política de notificaciones y las dos pruebas
  de archivo/borrado. Incluye ejercicio privado propio en el ejecutor sin MFA,
  resultado real cerrado y propiedad de la misma cita en las dos agendas.
- Dieciocho contenciones RC/RR reales en PostgreSQL17 local desechable: dos altas
  propias y alta propia frente a la última plaza comercial, en ambos órdenes.
- Seguridad: mismos 239 hallazgos de asesores antes/después, sin avisos nuevos.
- UI: reintento sin navegar antes de confirmar, borrador de nombre conservado,
  respuesta tardía tras cerrar sesión descartada y menú compacto sin desplazar
  los accesos habituales. «Para mí» no es una simulación de aislamiento externo.

La primera validación de publicación detectó que faltaba `profile_private` en
`BACKUP_SCHEMAS`; se incorpora a la copia/restauración existente y se conserva
la prueba que exige cubrir todos los esquemas declarados. Trainer sigue también
esa dependencia en su disparo de CI. No cambia cifrado, permisos ni destino.

Trainer Dev publicado automáticamente desde `b0392f8eef7333587ce29dfbb0b886df110769b9`,
run `40282825639` con validación y deploy correctos. Verificados por HTTPS revisión,
SHA-256 del JavaScript, entrada, cabeceras y WASM. Chrome acredita la entrada con
la cuenta solicitada, creación/recuperación de su ficha, biblioteca y calendario,
sin conversación propia, y **2/5 plazas antes y después**. No se han creado pautas
reales de ensayo ni se han tocado los creadores abiertos en otras pestañas.

ADMIN también publicado/verificado por HTTPS desde esa revisión. Su run
`40282825568` pasó pruebas y deploy, pero falló una lectura HTTP del job posterior
de retención; repetir solo los jobs fallidos terminó correctamente. Se añaden
reintentos limitados solo de lectura y diagnóstico cerrado, conservando los
controles de borrado y todos los avisos persistentes: 46 pruebas de herramientas
ADMIN y 17 Trainer correctas. El refuerzo queda comprobado en el run `40284404188`
desde `b438d42da089f578c4f33dc48e918bf7405d7ac7`: validación, deploy y retención
correctos, con revisión servida contrastada de nuevo por HTTPS. Trainer conserva
la versión funcional `b0392f8e`; los últimos cambios afectan a mantenimiento/docs.

El nombre editable y las etiquetas del deportista necesitan una nueva build
móvil; publicar Trainer no actualiza el iPhone ni acredita APNs. Las citas nuevas
reutilizan el recorrido profesional disponible en las instalaciones anteriores.
Queda pendiente la aceptación humana de autoasignación → ejecución física en la
app → consulta del resultado y del nombre en la nueva build móvil.

## Agenda general y pautas recibidas · 30/10/2026

La agenda profesional consulta también el calendario propio ya activado desde
Para mí. Reutiliza `get_trainer_shared_calendar` y `get_trainer_shared_workout`,
con el propietario de la sesión fijado; no crea una segunda planificación ni
vínculos al abrir Agenda. El adaptador solo admite el propio usuario y comprueba
su vínculo personal bajo RLS antes de usar el lector compartido existente. Sin
Para mí activado no crea datos ni intenta leer la cartera de otro entrenador.

Las sesiones de otros preparadores aparecen con su autor en mes, semana, día y
lista, y abren la receta en solo lectura. No se habilitan mover, adaptar, retirar,
archivar o borrar esas pautas. Las propias conservan sus acciones y no se duplican.
Los filtros de alumno y estado se aplican también a las recibidas: Habitual oculta
las retiradas, Retiradas las muestra y Todas reúne ambas; Archivadas corresponde
a la gestión propia. El contrato compartido no expone el archivo administrativo
del preparador ajeno. Para mí aplica el mismo filtro que Agenda a las pautas
recibidas, de modo que las retiradas quedan fuera de la semana habitual.
Los fallos de carga personal no ocultan las pautas propias;
se ofrece reintento y paginación independiente con aviso de calendario parcial.
La ruta se identifica por cuenta para descartar el estado al cambiar de usuario.

No se modifican SQL, permisos ni el consentimiento entre preparadores. Continúa
vigente la prueba transaccional de lectura propia de pautas ajenas y rechazo de
su retirada en `supabase/tests/trainer_self_training.sql`.

Comprobación local: análisis sin incidencias en las tres aplicaciones; baterías
completas de raíz (1.485, una omitida existente), ADMIN (365, dos omitidas
existentes) y Trainer (358), más una regresión adicional de semana de escritorio,
día y lista. Once regresiones de calendario cubren también filtros, duplicados,
consulta sin autoría, paginación, fallos y cambio de cuenta. La prueba SQL
transaccional vuelve a pasar en Dev con ROLLBACK. El editor compartido conserva
sus 223 pruebas correctas; diez regresiones verifican el ritmo realizado.

Publicación automática Dev comprobada el 30/10/2026: revisión `76572fe9`,
[Trainer 41093480231](https://github.com/jchjdev/entrenaop/actions/runs/41093480231)
y [ADMIN 41093480183](https://github.com/jchjdev/entrenaop/actions/runs/41093480183)
correctos en validación y despliegue. La verificación Garmin de esa revisión
termina también correctamente, sin publicar Garmin. Comprobación HTTPS posterior:
ambos portales sirven la revisión prevista, proyecto y entorno Dev, entrada de
recursos activa, cabeceras sin caché y MIME WebAssembly correctos. JavaScript:

- Trainer: `0476bbb242eb147dba1237f08b69082d2de0714645455270f4f5e758f418f355`.
- ADMIN: `4033924b2810bd20779c74f04c6c496024fa7ae3f7b06e53228b2f2ad012138e`.

La comprobación publicada acredita identidad e integridad de los recursos;
queda para Javier la aceptación visual con su cuenta tras recargar Agenda.
No se ha generado ni instalado una APK para esta corrección.

## Consulta de pautas recibidas en móvil · 02/11/2026

Se corrige una tarjeta sin acción en la agenda profesional móvil: una sesión
recibida podía verse como «Pendiente · Solo consulta», pero tocarla no abría
el entrenamiento. El estado pendiente y la autoría de otro preparador no eran
la causa. Ahora la tarjeta abre `/coach/agenda/received/:id` y vuelve a la
misma agenda al cerrar, sin recargar ni cambiar la semana elegida.

El puerto `receivedWorkout` solo acepta el identificador de la pauta. Su
adaptador fija tanto el propietario esperado como el alumno al usuario
autenticado y reutiliza `get_trainer_shared_workout`; no recibe un alumno desde
la URL ni consulta la pauta como si la hubiera creado el preparador actual.
Se convierte la versión recibida con el codec existente y se muestra mediante
`WorkoutTemplateContent`, como en Trainer web. Se reutilizan la carga, el error
y el reintento existentes. No aparecen acciones de asignar, adaptar, retirar
o comenzar desde el contexto profesional; la ejecución conserva su recorrido
personal. SQL, RLS y derechos comerciales no cambian.

Regresiones: abrir una pauta recibida pendiente, leer distancia y recuperación,
volver conservando la agenda, recuperar un fallo de carga, conservar la versión
publicada y rechazar un cambio de cuenta antes de la petición. Se mantienen las
pruebas de paginación, duplicados, canceladas y respuestas de semanas antiguas.
Análisis de raíz y Trainer sin incidencias; 21 pruebas focales y baterías
completas de raíz (1.706 correctas, una omisión previa) y Trainer (443 correctas).
La validación de la app instalada en iOS requiere compilar esta revisión.
