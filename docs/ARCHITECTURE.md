# Arquitectura de EntrenaOP

**Eliminación de cuentas · 28/12/2026, desarrollo:** el contrato de identidad
de `profiles` distingue cuenta Auth viva y referencia histórica seudónima.
Las FK históricas explícitas se validan en la transacción de retirada y los
recursos personales conservan las cascadas del esquema. El procesador reutiliza
el cierre de relaciones, las comprobaciones del catálogo y los circuitos de
pagos/medios. El servidor impide reutilizar la identidad retirada y mantiene
las consultas de los alumnos. El contrato Dart y los adaptadores se comparten
entre las composiciones de deportista y Trainer. El adaptador de firma
común de `trainer_access` resuelve las fotografías históricas sin cambiar
los identificadores de las ejecuciones ni incorporar dependencias de Storage
a la presentación o al dominio. [Contrato y límites](ACCOUNT_DELETION.md).

**Estado visual persistente · 05/11/2026:** ExpansionTile y los controles desplazables interiores usan identidades PageStorage distintas. ValueKey/GlobalKey conservan identidad/enfoque de widgets, pero no sustituyen ese aislamiento. Las cargas por expansión que pueden restaurarse durante build se difieren al siguiente frame y validan contexto vigente. Sin nuevo wrapper ni paquete. [Revisión transversal](audits/EXPANSION_STORAGE_2026_11_05.md).

**Autoría nativa versionada · 05/11/2026:** ADMIN y deportista consumen revisiones completas de baremos FAS/Tropa. El servidor fija cada preparación a su revisión; las RPC administrativas validan permiso/AAL2, concurrencia y publicación atómica. Las proyecciones de mínimos mantienen los adaptadores deportivos existentes; los nuevos resultados FAS guardan snapshot calculado. Los recursos publicados son inmutables y los clientes anteriores conservan semilla o reciben incompatibilidad explícita. [Contrato y comprobación](BUILTIN_ASSESSMENT_AUTHORING.md).

**Consulta ADMIN de catálogos integrados · 05/11/2026:** un adaptador de solo lectura consulta las tablas vigentes de FAS/Tropa y sus objetivos; el router inyecta su repositorio opcional. La ficha no confunde ausencia de filas configurables con falta de definición. No importa features del deportista ni cambia RLS/RPC o motores. Esta primera consulta queda como adaptador de lectura dentro de la autoría versionada descrita arriba. [Contrato y propuesta pendiente](audits/ADMIN_CREATORS_PREPARATIONS_2026_11_05.md).

**Fronteras de preparación · 03/11/2026:** `PreparationOverview` concentra la
elección de presentación sin cambiar `activeProgram`. Detalle y catálogo protegen
cargas por versión y cierre; el router delimita cuenta/objetivo/semana. Un helper
de presentación reutiliza o sustituye la consulta ficha/plan con APIs públicas de
go_router y devuelve la semana al padre, conservando el origen. La configuración
no hereda fechas históricas de esa consulta. `PreparationSetupProgressStore`
guarda únicamente un paso estable por titular/objetivo con el adaptador existente
de SharedPreferences; nunca valida, activa ni concede acceso. El formulario
reutiliza restricciones previas y las guardas de borrador. Los diálogos tienen
propietario y se retiran al desmontarlo sin cerrar rutas ajenas. Sin paquetes,
SQL, contratos remotos ni cambios de algoritmo. [UI-067](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#preparación-configuración-y-consulta--03112026).

**Cierre manual sin registro completo · 03/11/2026:** intención explícita con
repositorio/caso de uso, cola por propietario y RPC idempotente propia. La marca
de cierre declarado vive en la ejecución; las series sin resultados no cambian.
Servidor valida propiedad y ámbito: sesiones sueltas `system`/`user` o rutinas
repetibles, nunca pautas protegidas ni programas por fases. El cierre normal y
los cierres acreditados de dispositivos conservan sus contratos.
La materialización de programas Free distingue su copia editorial del algoritmo
adaptativo mediante un contexto privado de inicio limitado a plantilla, titular
y transacción. Lo crea y retira el RPC autorizado; no lo aporta Flutter.
[Detalle](PROGRAMAS_GUIADOS.md#terminar-sin-registrar-todo--prg-010--03112026).

**Resultado Apple parcial · 03/11/2026:** la finalización acreditada del reloj
se separa de la atribución de intervalos a series. Un recibo privado de Apple
permite cerrar la sesión preservando series sin atribución; no abre la
finalización manual de series pendientes. Las proyecciones deportivas filtran
las medidas nativas antes de entregarlas al DTO común y a sus tarjetas
plegables. Los lectores del titular y profesionales mantienen sus controles
previos; ninguna grabación reemplaza automáticamente otra ejecución cerrada.
[Contrato](DEVICE_APPLE_WATCH.md#resultado-parcial-y-grabaciones-por-dispositivo--03112026).

**Ajustes y soporte · 02/11/2026:** AppSupportResources y OpenSupportLink separan
los destinos públicos del lanzador de plataforma. El router compone recursos,
launchUrl y diagnóstico mínimo; no se añaden capas ni paquetes para un borrador
de correo. Las subrutas de Ajustes conservan estado en una renovación y remontan
por propietario al cambiar de cuenta. Notificaciones reutiliza su coordinador y
persistencia originales. `/privacy` y `/terms` son documentos informativos
públicos estáticos, sin datos de cuenta. No amplían permisos de otros recursos.
El correo no implementa la baja de cuenta; sigue necesitando un contrato de datos.

**Inicio adaptativo y pérdida de Pro · 02/11/2026:** la guarda comercial se
aplica al núcleo `trainer_private.start_workout_execution` después de la
autorización y la recuperación de una ejecución abierta, antes del único
INSERT. Por ello cubre agenda, inicio revisado, plantilla y dispositivos sin
alterar las asignaciones del preparador ni los recursos Free. `pro_required`
se expone como metadato de lectura en preview, setup y resumen, fuera del hash
de prescripción y del estado deportivo persistido. Los adaptadores lo traducen
a `proRequired`; el cliente presenta consulta, bloquea nuevos inicios y convierte
una denegación comercial durante el inicio en una vista de lectura sin reintento.
Revalidar el acceso no comienza automáticamente una sesión. No hay concesiones
locales, borrados de historial ni cambios al algoritmo o a la intención guardada.
[Contrato y verificación](PRO_LAUNCH.md#implementación-y-comprobación-del-0211).

**Entrenar y consulta adaptativa · 02/11/2026:** `TrainingHubPage` conserva su
`TabController` y `DashboardCubit`; presenta Preparación, Programas y
Disponibilidad. La gestión se desplaza a `/plan/preparations` y conserva todos
los objetivos, sin repetirlos en la portada. Las URLs antiguas `tab=plans` y
`tab=preparations` llegan a Preparación; `tab=programs` abre Programas.
`/plan/goal/:goalId/plan` compone `AdaptivePlanCubit` con los puertos existentes
de preparación y el nuevo `PublishedAdaptiveWeekRepository`, inyectado mediante
GetIt. Su adaptador consulta las decisiones publicadas de fuerza y carrera bajo
RLS, con filtros explícitos de cuenta, preparación, lunes y versión vigente.
No llama a calcular, avanzar, publicar ni activar. Esto conserva la consulta de
la pauta retirada al pausar, sin recrearla con el algoritmo actual. La pantalla
lee fases reales, sesiones y dosis publicadas; los entrenamientos vigentes usan
la vista previa exacta y los resultados el historial existente. Configurar o
retomar sigue pasando por la ruta `training` y su gate Pro. Los controladores se
identifican por cuenta/preparación/semana y descartan respuestas tardías; la
renovación de la misma identidad conserva estado. No cambian SQL, permisos,
dependencias ni los ejecutores.

**Perfil y acceso profesional · 01/11/2026:** se retira el selector superior del
shell. `WorkspaceNavigationScope` expone únicamente callbacks de presentación
para entrar en la rama profesional y volver a la última rama personal distinta
de Perfil, con Perfil como alternativa de entrada directa. El controlador por
cuenta conserva el contexto; la visibilidad del acceso no concede permisos.
`/profile/edit` y `/profile/settings` son tareas raíz fijadas a la identidad y
conservan la renovación de sesión. Se reutilizan los repositorios y procesos de
nombre, nacimiento y foto; no se consulta nacimiento desde la portada. Las
conexiones conservan `/profile/connections` y acceso directo desde Perfil.
Las opciones personales reutilizan `ProfileOptionTile` para dar ancho completo
al texto ampliado. `ConversationView.appBarActions` permite componer el retorno
en su cabecera existente, sin modificar el comportamiento de otros consumidores.
`WorkflowExitRegistry` mantiene la guarda mientras su handler siga montado y la
libera cuando la vista lo retira: aceptar una salida de rama no equivale a
desmontar su pantalla. La liberación comprueba identidad para no retirar la
guarda de una vista sustituta. Perfil y edición filtran estados transitorios de
autenticación sin perder el nombre, la foto ni las consultas de la misma cuenta.
[Reparto y contratos](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#revisión-de-perfil-y-acceso-profesional--01112026).

**Vista previa pautada · 01/11/2026:** `workout_schedule` incorpora entidad y
puerto Dart, casos de uso, adaptador Supabase fijado al usuario y un Cubit propio.
La ruta raíz `/plan/week/session/:scheduledId` reutiliza `WorkoutPreviewContent`
y deja el inicio en una acción explícita. La consulta estable no escribe; el
inicio revisado comprueba propietario, versión asignada y revisión antes de
delegar en el proceso existente. Los cambios concurrentes obligan a revisar de
nuevo. Calendario y vista previa descartan datos tardíos de otra cuenta.
No se añaden dependencias ni se cambia la política de acceso al catálogo.
[Contrato, RPC y verificación](SCHEDULED_WORKOUT_PREVIEW_2026_11_01.md).

**Navegación personal · 01/11/2026:** se conserva `StatefulShellRoute` y sus
índices históricos. Perfil y Evolución comparten la rama 3, con `/profile` como
entrada; la barra presenta `[0, 1, 2, 4, 3]` y la rama profesional sigue en 5.
Las tareas de edición conservan navegador raíz y `WorkflowDraftGuard`.
`TrainingHubPage` compone tres caras con `TabController`, el resumen existente y
el catálogo de programas seguidos mediante `GuidedCatalogCubit`; no añade capas
de dominio ni consultas de datos desde widgets. El resumen de avisos personal
existente alimenta Preparador y permanece separado del profesional. Perfil se
identifica por cuenta para descartar consultas tardías de otra identidad. No
cambian repositorios, migraciones, permisos ni dependencias.
[Contrato de navegación](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#reorganización-aprobada--01112026).

**Contacto desde el directorio · 31/10/2026:** `trainer_access/contact` separa
dominio y puerto Dart puros, adaptador Supabase fijado a la cuenta y composición
de `ConversationView`. La entidad `TrainerMessage` se extrae sin cambiar su
contrato y se reexporta para los consumidores actuales. Se declara el paquete
interno `entrena_ui`, ya utilizado por las apps; no se añaden paquetes externos.
`contact_threads` guarda participantes/estado/aviso. Los mensajes y lecturas
siguen en sus tablas existentes; el contexto exige relación o contacto, nunca
ambos. Al insertar el vínculo activo, un trigger enlaza los mensajes conservando
sus identificadores y lecturas; los reintentos y la transición comparten bloqueo
por alumno. No cambia el contrato de invitaciones ni sus cupos. RPC invoker
públicas, implementación privada y acceso directo a tablas revocado.
[Contrato y evidencia](TRAINER_PLATFORM.md#primer-contacto-en-el-chat-existente--31102026).

**Fotos personales de usuarios · 31/10/2026:** `trainer_access/profile_photo`
separa el contrato Dart puro, el adaptador Supabase fijado a la cuenta y el
avatar compartido. Perfil compone selección/encuadre y edición mediante inyección;
Trainer recibe solo la referencia opcional y el lector autorizado. No hay imports
entre aplicaciones ni paquetes nuevos. Metadatos en `profile_private.photos` y
archivos en un bucket privado: el servidor decide titular/vínculo/acceso/MFA y
protege revisiones y limpieza. La ficha pública conserva su foto independiente.
[Contrato y evidencia](PRODUCT.md#fotos-personales-de-los-usuarios--31102026).

**Directorio · piloto Dev · 31/10/2026:** el permiso temporal individual se
separa de las ofertas comerciales en `directory_private.dev_pilot_members`.
La elegibilidad valida periodo, revocación, acceso profesional y emisor Auth Dev;
el servidor limita el ensayo a fichas solo app. Se mantiene la firma de las RPC;
el payload de publicación exige la aceptación V2, registrada por revisión.
`directory/policy.dart` conserva los textos independientes de Flutter; búsqueda,
ficha y editor comparten su presentación, y el adaptador incorpora la versión.
[Contrato](TRAINER_PLATFORM.md#piloto-con-javier-y-ervi--31102026).

**TRN-048 · 30/10/2026 · acciones profesionales móviles:**
`CoachPlanningRepository` separa biblioteca y escrituras de la proyección de
consulta anterior. Su adaptador Supabase usa las fachadas profesionales vigentes,
la identidad fijada y el repositorio compartido de citas. AppRouter lo inyecta por
cuenta dentro de la guardia profesional; no hay imports desde `trainer_app`.
Las rutas de escritura registran `WorkflowDraftGuard`, fijan operación/payload al
enviar y conservan borrador al alternar espacios. Notas, movimientos y citas
mantienen revisiones; las escrituras finales siguen autorizadas por servidor.
Sin migraciones, nuevos permisos ni cambios de dependencias.
[Contrato y límites](TRAINER_MOBILE_WORKSPACE.md#planificación-ligera--trn-048--30102026).

**TRN-047 · 30/10/2026 · presentación móvil profesional:**
`coach_mobile_style.dart` concentra la densidad y tarjetas de consulta. AppShell
aplica el tema únicamente a su rama profesional y adapta el selector de espacio
sin modificar la escala del sistema. No importa Trainer web ni añade transporte.
El lector común `TrainerWorkoutResultContent` acepta una cabecera opcional en
su propia lista, evitando dos zonas de desplazamiento en móvil; los consumidores
web conservan su composición por defecto. Los fixtures están fuera de `lib/` y
el target local de revisión no utiliza cuentas ni se publica.
[Contrato y límites](TRAINER_MOBILE_WORKSPACE.md#ajuste-de-consulta-móvil--trn-047--30102026).

**TRN-046 · 29/10/2026 · limpieza protegida de archivos:**
`entrena_ui` aporta la vista de mantenimiento; cada portal conserva su adaptador
y contexto. Una cola transaccional por archivo comprueba referencias y bloquea
nuevos enlaces antes de delegar en `trainer-media-cleanup`. Storage y Bunny se
eliminan por sus API; la cuota se descuenta una sola vez tras confirmar ausencia.
Los fallos conservan reserva y recibo para reintentar; la papelera, los borradores
abiertos y las instantáneas históricas siguen protegiendo sus medios. La limpieza
no exige cupo disponible ni suscripción activa, pero sí identidad, sesión vigente
y doble factor. ADMIN oficial y biblioteca privada siguen separados.
[Contrato y estado](TRAINER_PLATFORM.md#limpieza-protegida-de-medios--trn-046).

**TRN-045 · 29/10/2026 · ciclo de biblioteca:** Trainer y ADMIN comparten
`CatalogTrashView` en `entrena_ui`, con adaptadores por contexto. La familia
privada se retira sin alterar recetas asignadas; el servidor coordina versiones,
referencias y purga con recibos/sellos y bloqueos por recurso/familia.
`selectable` permite renderizar referencias históricas sin ofrecerlas para
nuevas recetas. ADMIN conserva su contrato de sesiones/programas e incorpora
ejercicios oficiales; recuperar no publica. Medios y cuotas de archivos mantienen
su gestión independiente. Solo Dev. [Contrato y evidencia](TRAINER_PLATFORM.md#gestion-de-la-biblioteca--trn-045--29102026).

**TRN-041 · 28/10/2026 · citas independientes:** `trainer_private.appointments`
separa citas de `scheduled_workouts`. La relación fija sus participantes. Los RPC
profesionales exigen autor, acceso vigente, relación activa y MFA; el alumno
consulta solo sus citas y decide su recordatorio. Revisión CAS, UUID estable y
bloqueo por autor protegen reintentos, cambios y solapamientos concurrentes.
`packages/trainer_access/trainer_appointments.dart` comparte contrato y adaptador
entre Trainer y la app, sin dependencias de sus editores. Los extremos de la
rejilla horaria se convierten en servidor a la zona de preferencias del autor;
el movimiento conserva zona original y duración. El feed v2 incorpora citas;
las API anteriores las excluyen y el cliente conserva compatibilidad con ellas.
La capacidad push queda ligada al binding de la instalación, sin sustituir su
consentimiento. [Detalle](TRAINER_APPOINTMENTS.md).

**COM-022 · 28/10/2026 · contratación propia en Dev:** Trainer permite registro,
MFA y compra propia antes de tener habilitado el panel, sin exponer recursos
profesionales. La Edge Function `trainer-commerce` adapta Stripe sandbox al
dominio existente. `commerce_private` conserva ofertas, pedidos, recibos y
eventos; solo el servidor escribe evidencia. `trainer_access` mantiene el
contrato efectivo consumido por las apps, proyectando el máximo cupo vigente
entre regalo manual y periodo pagado, sin sumar fuentes. Un trabajo de Cron
restaura la fuente alternativa cuando vence la mayor; el vencimiento se deniega
en servidor aunque Cron se retrase. No se duplica Auth ni se concede Pro.
[Contrato y límites](TRAINER_COMMERCIAL_CONTRACT.md#contratacion-propia-en-dev--28102026).

**Ajustes comerciales · 23/12/2026:** el adaptador de Stripe comparte la
resolución de cargo, InvoicePayment y factura canónicos para devoluciones y
contracargos. PostgreSQL conserva ambos hechos por separado de los recibos;
la retención de un periodo en disputa es reversible y se concilia con los
periodos posteriores y las devoluciones. El contrato de acceso profesional
existente sigue consumido por Trainer y la app del deportista. El estado de
suscripción permite mostrar la suspensión y acceder al portal. Las fuentes
independientes y las relaciones conservan sus propios derechos e historial.
[Contrato](TRAINER_COMMERCIAL_CONTRACT.md#renovación-y-contracargos-en-stripe-sandbox--23122026).

**INT-023 · 28/10/2026 · primer adaptador Apple Watch:** dominio y puertos en
`features/apple_watch`, composición en router y WorkoutKit aislado en el plugin
iOS existente. El servidor reutiliza la receta autorizada y el compilador deportivo;
Garmin y Apple comparten derechos comerciales, conservando transportes distintos.
Referencia estable por cuenta/cita, revisión, sesión, intento y exclusión protegen
las operaciones. El ACK local no acredita recepción ni ejecución. Solo Dev y
aceptación física pendiente. [Contrato](DEVICE_APPLE_WATCH.md).

**Retorno Apple · 31/10:** un caso de uso puro separado del programador recoge
observaciones al arrancar/reanudar la app; HealthKit y la sesión Supabase quedan
en adaptadores. La referencia de `HKWorkout.workoutPlan` y el compilador nativo
común identifican la pauta; servidor revalida dueño, consentimiento y fuente.
El resumen se conserva con revisiones privadas y se proyecta por cita al
deportista y a su preparador vigente mediante widgets comunes. No se transforma
un total en series completadas ni se crea RPE. Garmin conserva su recorrido.
El adaptador Apple implementa además el puerto común de revisión de resultados:
intervalos HealthKit medidos, distancias opcionales, esfuerzo registrado y
confirmación idempotente que usa inicio/completado/cierre de ejecución existentes.
No hay dependencia de OAuth ni del repositorio Garmin; ambos conservan la misma
revisión de correspondencias y los controles del servidor. Las pruebas ficticias
no crean ejecuciones. Lectura física de este nuevo retorno pendiente. [Contrato](DEVICE_APPLE_WATCH.md#retorno-automatico-de-pautas-propias--31102026).

**Retorno acreditado · 01/11:** el aviso HealthKit despierta el mismo sincronizador
autenticado mediante un puerto, sin otra bóveda de tokens. Apple enlaza por
WorkoutKit; Garmin normaliza en su adaptador los pasos nativos y el dominio los
contrasta con versiones enviadas. PostgreSQL revalida concesión, lease, fuente,
revisión y día real dentro de siete días. Se reutiliza la ejecución Core,
idempotente y transaccional, con RPE NULL si no existe. Una operación separada
del titular permite añadirlo después. Ambigüedad o falta de evidencia conserva
revisión. El consentimiento para otro preparador es separado y revocable: puerto
de preferencias en `trainer_access`, sesión fijada en el adaptador y proyección
SQL por lista positiva. No concede edición ni expone notas, revisiones privadas
o medios. La vista Trainer reutiliza el resultado común y revalida al reanudar,
actualizar o cambiar identidad/alumno; descarta respuestas anteriores.

**TRN-038 · 28/10/2026 · enlaces de invitación:** el codec se comparte en
`trainer_access`; Trainer adapta canal de envío y página pública. La app nativa
conserva intención en memoria y una ruta sin secreto, separada del retorno Auth.
Supabase se inicializa antes de escuchar invitaciones; `invitation` evita PKCE.
El recurso se consulta solo con sesión, aceptación explícita y repositorio fijado
por dueño. El servidor contrasta destinatario con email confirmado de Auth y
mantiene las RPC/locks de admisión existentes. No hay nuevo proveedor ni copia
del editor, ni SDK nuevo: `app_links` 7.2.1 y `url_launcher` 6.3.2 ya estaban
resueltos transitivamente y pasan a dependencias directas donde se consumen.
[Contrato, límites y validación](TRAINER_ACCESS_2026_10_20.md#invitacion-por-enlace--trn-038--28102026).

**TRN-037 · 28/10/2026 · avisos profesionales:** `trainer_access` comparte el
puerto de preferencias y acuses de vídeos entre web y móvil. El coordinador
nativo conserva transporte/instalación y distingue apertura personal y
profesional; el servidor resuelve el recurso y la guardia conserva MFA. La cola
privada existente incorpora dos categorías profesionales por teléfono con
referencias a fuentes y generación. El consentimiento personal se mantiene por
instalación, independiente del profesional por cuenta; renovar no reactiva canales.
Los mensajes usan sus recibos compartidos; los vídeos solo alertan listos y
compartidos, y admiten acuse de visto independiente de la corrección. Mismo
programador, worker y Firebase Dev; sin nuevos proveedores ni producción.
La apertura nativa usa una generación de identidad independiente de la renovación
de instalación: reanudar o renovar el token de la misma cuenta no cancela la ruta
pendiente; salir y reentrar, incluso con el mismo ID, sí la invalida. El 29/10 se
acepta en beta.3 la conversación en caliente y la técnica sin proceso previo.
[Contrato y validación](TRAINER_PUSH_NOTIFICATIONS_2026_10_24.md).

**TRN-036 · 28/10/2026 · dos espacios en la app:** el módulo
`lib/features/coach_workspace/` separa dominio, adaptación RPC y presentación
móvil. No importa aplicaciones web: comparte `trainer_access`, conversación y
lector de resultados. Una sexta rama del shell personal contiene las cuatro
ramas profesionales; conserva pilas, identidad y doble factor. La consulta
paginada de vídeos reutiliza permisos y no devuelve URLs; los recursos se
autorizan de nuevo al abrirlos. Solo Dev, sin tablas/derechos nuevos.
[Contrato y límites](TRAINER_MOBILE_WORKSPACE.md).

**Connect IQ · 27/10/2026 · INT-021:** Beta 1.6 incorpora `CiqLibrary` para
recuperar un alias exacto previamente solicitado en la biblioteca general si
no aparece en la propia. No transfiere propiedad ni elimina contenido. Mantiene
autorización vigente antes de abrir. `CiqAutoSync` consulta manifiesto y solicita
un FIT por evento de 15 min; el diario acotado distingue solicitado, recibido y
verificado, con tres intentos y margen de 30 min. Generaciones y credencial
descartan callbacks antiguos; no se llama a PersistedContent en background.
Activación inicial tras lista válida, preferencia posterior respetada y sin
avisos en ese modo. Preparado/probado; aceptación física de 1.6 pendiente.
[Contrato](DEVICE_GARMIN_TRAINING.md#reconocimiento-y-descarga-automatica--int-021).

**Beta Android privada · 27/10/2026:** las tareas release requieren firma
privada explícita, sin fallback debug. El helper Windows compila con Firebase Dev,
estampa identidad de fuentes y verifica certificado fijado, paquete, permisos y
recursos nativos antes de preparar APK/manifiesto. Conserva el application ID y
los contratos de cuenta/servidor; una instalación debug previa no admite esa
actualización directa. [Circuito y custodia](ANDROID_BETA.md).

**Connect IQ Beta · 27/10/2026 · INT-018:** variante de distribución privada con
UUID independiente de Dev y servidor exclusivamente Dev. Comparte lógica y
generador de fuerza; carrera mantiene Training API y su sincronización automática.
La ficha Beta utiliza `GET garmin-ciq/privacy`, texto público estático sin SQL,
con los mismos límites de entorno; no cambia la autorización de cuenta/reloj.
176 pruebas servidor, tipos estrictos y contrato SQL con ROLLBACK correctos.
Exportación IQ verificada con el SDK contra la clave original. Ficha creada,
inicialmente Pending Scan; instalación e inicio Store aceptados físicamente
después por Javier en fēnix 8 con Beta 1.3 y código nuevo. Vinculación posterior
confirmada en su cuenta secundaria; se prepara una muestra de fuerza para esa
cuenta. Javier confirma una sesión y apertura con dosis/descanso correctos: entrega
privada desde Beta Store aceptada. Revocación Beta contrastada en servidor y
aceptada físicamente por Javier. Vínculo nuevo y lista recuperados; una apertura
fallida se recupera al reiniciar y la repetición vuelve a abrir sin reinicio.
La causa no queda identificada. Beta 1.4 (INT-019) sustituye la lista por una
vista de apertura con flujo de una autorización/un intento, descarta callbacks
tras salir y separa errores nativos de actualización. Conserva revalidación en
servidor, UUID y ajustes; 25 pruebas por variante y firma correctas, actualización
privada 1.4.0 registrada en Store. Después de un timeout -300, Javier recupera
consulta y apertura con contenido. 1.4.1 distingue transporte de denegación y
reintenta con flujo/autorización nuevos; ajusta texto al círculo. Treinta pruebas
por variante, firma y revisión visual correctas. Javier confirma **TODO EN ORDEN**
al comprobar instalación 1.4.1, textos y apertura: aceptación física de esos pasos.
Actualización registrada en Store como **1.4.1 (Internal: 3)** en la misma ficha BETA.
[Distribución y límites](../connect_iq/store/BETA.md).

**Connect IQ privado · 26/10/2026 · INT-017:** `garmin-ciq` separa JWT de la
cuenta y capacidad propia del reloj; fachada de servidor sobre tablas privadas
cerradas, hashes de credenciales/códigos y exportaciones inmutables por revisión.
Reutiliza `garmin_access`, `training_source`, instantánea y generador FIT; valida
permiso y revisión en cada descarga. Flutter confirma el código, lista y revoca
con cuenta esperada. El reloj exige manifiesto vigente antes de abrir en Fuerza,
sin borrado automático. Background opcional consulta huella de cambios y puede
pedir abrir la app una sola vez por huella, con consentimiento propio del reloj.
Aplicado en Dev y transporte privado aceptado físicamente el 27/10. `ciq-private-2`
usa alias nativo ASCII corto y producto FIT 2; el manifiesto conserva el título
completo y detecta el cambio de representación. Ese ajuste llegó sin cambiar el
PRG 1.0; el generador compartido mantiene producto 1 por defecto. 175 pruebas de
servidor correctas. El PRG 1.3 suspende eventos al abrir y programa cada 900 s al
salir de la instancia de primer plano, según BackgroundTimer del SDK; evita usar
`AppBase.isActive()` como detector de primer plano en el servicio. Dieciséis
pruebas Monkey C correctas. Aceptados físicamente el 27/10 aviso con app cerrada,
aceptación, descarga en primer plano sin errores y una sola entrada vigente.
No acredita importación con app cerrada, limpieza nativa, Store u otros modelos.
[Contrato](DEVICE_GARMIN_TRAINING.md#cuenta-y-entrega-privada--int-017--26102026).

**Connect IQ · 26/10/2026 · puente FIT sintético aislado:** `connect_iq/` descarga
mediante Communications FIT y valida identidad/nombre en `getAppWorkouts()` antes
de abrir el intent nativo. `garmin-ciq-probe` solo sirve una muestra fija en Dev,
sin SQL, cuentas o recetas del cliente, reutilizando `garmin/strength_fit.ts`.
No cambia Training API, OAuth ni retorno. Transporte y presentación aceptados
físicamente en fēnix 8; autorización privada y background son trabajo posterior.
[Contrato y límites](DEVICE_GARMIN_TRAINING.md#puente-connect-iq--int-016--26102026).

**Planificación propia · 26/10/2026:** «Para mí» reutiliza relaciones y citas
profesionales con identidad propia explícita, sin cupo ni otro usuario. La admisión,
gestión y calendario excluyen esa relación de sus contadores externos. El nombre
editable se limita a `profile_private`, fachada invoker y propietario/token fijados;
no mezcla autorización con metadata editable.
[Contrato](TRAINER_SELF_TRAINING.md).

**Citas profesionales · 25/10/2026:** estado privado de archivo/revisión y recibos
idempotentes, sin añadir estados al calendario del alumno. Los enlaces Garmin
marcan la misma fila privada que serializa el borrado. Las consultas filtradas
son aditivas, filtran antes de paginar y conservan la proyección Garmin READ ONLY.
[Contrato](TRAINER_CLIENT_PLANNING.md#archivo-y-borrado-de-asignaciones--25102026).

**Avisos profesionales · 25/10/2026:** eventos íntegros en `student_notices`,
proyección agrupada con generación de lectura y preferencias CAS por cuenta.
La cola privada separa instalación/cuenta/grupo, conserva generaciones durante
el envío y revalida permisos/horarios antes de FCM. El Cron existente añade
recordatorios deduplicados por fecha; no se modifica identidad, Pro ni autoría.
[Contrato y evidencia](TRAINER_PUSH_NOTIFICATIONS_2026_10_24.md#agrupación-y-recordatorios--25102026).

**Garmin · 25/10/2026:** la proyección privada de progreso por cita se añade
a las fachadas autenticadas existentes del deportista y de agenda profesional.
No modifica cola ni concesiones y filtra la asignación por autor. El modelo puro
`DeviceTrainingProgress` reside en `workout_core`; su presentación plegable común
en `workout_editor_ui`. La orquestación conserva causas de recibos fallidos y el
adaptador confirma calendario tras actualizar fecha. El snapshot privado comparte
receta/autoridad; la fachada de envío conserva sus bloqueos y la consulta usa una
proyección sin FOR SHARE. La prueba coteja objetivo consultado y objetivo del worker
para detectar divergencias de política. Editor, receta, autoridad y
cierre de resultados conservan sus contratos.
[Alcance](DEVICE_GARMIN_AUTOMATIC_SYNC.md#revisión-del-ciclo-completo--25102026).

**TRN-032 · 25/10/2026:** ADMIN y Trainer comparten transporte, activación por
versión y recuperación en `tools/static_web_deploy.py`; conservan adaptadores,
verificadores HTTPS, cuentas confinadas, secretos, entornos y workflows propios.
Trainer queda habilitado después de configurar su cuenta confinada y secretos;
la validación y la transferencia reales se acreditan por portal. [Contrato](TRAINER_DEPLOYMENT_2026_10_25.md).

**TRN-031 · 25/10/2026:** `TrainerClientPlanningPage` compone biblioteca,
calendario y detalle con `ProfessionalEditorWorkspace`; los creadores se abren
con sus checkpoints y devuelven identidad confirmada al contexto del alumno.
La semana combina citas por ID y mantiene consultas propias/compartidas separadas.
Objetivos añade revisiones privadas por pareja y reutiliza los protocolos y
validadores de pruebas; lectura histórica, CAS/recibos y permisos residen en
servidor. No se amplía la compartición del calendario a resultados ajenos.
[Contrato](TRAINER_CLIENT_PLANNING.md).

**TRN-030 · 25/10/2026:** `entrena_ui` aporta el marco profesional, rejillas,
composición biblioteca/contenido/detalle y el contexto de escritorio. Se activa
solo desde los portales y sus ventanas de edición; el deportista conserva su
presentación. `workout_editor_ui` conserva un único estado y sus checkpoints,
incorpora ejercicios/tramos y sesiones desde el catálogo autorizado y reordena
las referencias existentes. Los portales aportan rutas, repositorios y permisos;
el calendario prepara la misma operación revisada que los botones. Los arrastres
se limitan a su instancia y las fichas/conversaciones se identifican por cuenta
y recurso al navegar. No cambia RPC, RLS ni el esquema.
`ProfessionalAppearance` acota los tokens de escritorio al marco y sus editores;
las superficies del deportista no heredan esa densidad. `EntrenaCard` conserva
portadas y acciones al aplicar su variante plana profesional.
Desde el 30/10, ambos portales envuelven su `MaterialApp` con
`ProfessionalThemeScope`: preferencia claro/oscuro local y controlador de
presentación en `entrena_ui`, con adaptador web condicional. Reutilizan las
paletas y el mismo botón; el router permanece estable al alternar. No se añade
estado de dominio ni persistencia en servidor. El deportista no activa esta
preferencia. [Contrato visual](VISUAL_DESIGN.md#tema-claro-profesional--30102026).
El lienzo y las propiedades del creador usan los mismos modelos y controladores;
no hay dos formularios montados para una posición. La selección tiene identidad
propia para no reutilizar los valores internos de otra posición. Las fases
plegadas conservan sus campos y la validación las revela antes de guardar.
`ExerciseForm` comparte ficha, medios y operación entre ambos portales; el
contexto profesional se inyecta también al abrirlo sobre el Navigator raíz.
La conversación conserva su UUID de reintento y fija el compositor al pie solo
en escritorio profesional.
[Contrato y estado de entrega](TRAINER_DESKTOP_2026_10_25.md).

**TRN-029 · 24/10/2026:** Los trabajos contextuales reutilizan checkpoints y
finalización revisada del editor común. Las etiquetas privadas reutilizan el ledger
y aislamiento de preferencias por propietario/contexto. El transporte push nativo
es opcional y requiere activación expresa en Android Dev; Apple/APNs sigue
pendiente. Supabase conserva identidad, avisos y permisos.
Una cola privada por instalación usa generaciones, lease y CAS; el worker FCM
requiere JWT de servicio, secreto propio y activación doble. No incorpora Firebase
como proveedor de cuentas ni base de datos.
[Recuperación](TRAINER_SESSION_WORK_DRAFTS.md),
[etiquetas](TRAINER_EDITOR_PREFERENCES.md) y
[push preparada](TRAINER_PUSH_NOTIFICATIONS_2026_10_24.md).

**Calendario compartido por alumno · TRN-028:** La relación deja de ser exclusiva por
alumno: un trigger serializa la admisión y limita parejas activas. Las funciones invoker
delegan en internos con controles de identidad, MFA, acceso, vínculo y consentimiento
revisionado. La lectura específica por alumno/cita no amplía RLS del catálogo ni
asignaciones. Los contratos de trainer_access y la vista común de pauta evitan duplicar
creadores.
[Contrato y evidencia](TRAINER_MULTI_COACH_2026_10_24.md).

La revisión histórica comparte instantáneas y comparación pura en `workout_core`
y controles de lectura en `workout_editor_ui`. Los consumidores aportan sus
adaptadores y repositorios autorizados; ni el filtro ni la comparación escriben
resultados, amplían permisos o dependen de Garmin. El emparejamiento conserva
plantilla/versión, bloque, posición y variante. La lectura es paginada y bajo
demanda. [Contrato](TRAINER_PRIVATE_WORKOUTS.md#revisión-y-comparación--24102026).

INT-013 amplía el contrato de envío con una receta pura de fuerza convencional;
el adaptador Garmin contiene sus equivalencias de ejercicio y `STRENGTH_TRAINING`.
La observación de fuerza V2 guarda series, repeticiones y carga reales sin
distancia ficticia. Comparte servicios de cuenta, entrega, revisión y cierre
con carrera, manteniendo los snapshots de carrera anteriores. No duplica
editor, ejecución o reglas profesionales para las tres apps.
[Cobertura y límites](DEVICE_GARMIN_TRAINING.md#fuerza--recorrido-solicitado-int-013).

INT-012 añade observación de carrera y aplicación mediante puertos, adaptador
FIT Garmin y confirmación SQL atómica que reutiliza la ejecución existente.
El SDK oficial queda en servidor; Flutter tiene repositorio y Cubit propios.
Evidencia privada inmutable, idempotencia y lease compartido con envío/retirada
mantienen separados recibir, asociar y completar. Los totales medidos conservan
precisión y no se calculan desde la fecha de confirmación.
[Retorno de actividad](DEVICE_GARMIN_ACTIVITY_RETURN.md).

UI-061 reutiliza tarjetas y arrastre comunes para carrera y fuerza. El estado
de plegado es efímero; reordenar mueve las identidades y controladores completos,
incluidas excepciones e entradas incompletas. No cambia dominio, codecs, SQL,
bindings ni permisos de los consumidores. Fuerza conserva sus siete formatos.
[Creador de fuerza](WORKOUT_EDITOR_SHARED_2026_10_22.md#fuerza-compacta--ui-061).

INT-011 añade agrupación de presentación y tarjetas plegables al paquete común
del editor. Se mantienen los pasos planos V2, snapshots schema 1 y autoridades
de cada consumidor; no introduce otro modelo de sesión ni cambios SQL.
[Detalle de presentación](WORKOUT_EDITOR_SHARED_2026_10_22.md#creador-de-carrera-compacto--int-011).

INT-010 añade el ciclo automático de las citas de carrera mediante un dominio
de sincronización, un puerto de ciclo de vida del fabricante y una cola privada
de servidor. Reutiliza la primera entrega y el lease de conexión; observa las
publicaciones existentes sin modificar los flujos de Trainer o del algoritmo.
[Arquitectura y recuperación](DEVICE_GARMIN_AUTOMATIC_SYNC.md).

## Creador único en las tres apps · INT-008 · 22/10/2026

Deportista, ADMIN y Trainer consumen `WorkoutEditorPage` del paquete
`workout_editor_ui` para carrera y fuerza. Las páginas personales anteriores
son fachadas sobre `PersonalWorkoutEditor`: catálogo, recuperación local y
guardado mediante su Cubit, sin repetir el formulario o su proyección. El
paquete recibe opcionalmente persistencia local opaca o binding durable;
no obtiene SDK, identidad ni permisos del consumidor. INT-009 amplía la receta
de `workout_core` con tipos de paso y finalización manual; un codec separado
persiste metadatos V2 en columnas JSONB aditivas de receta/ejecución. Las recetas
V1 conservan sus datos y huellas. Los bindings siguen propios de cada app.
El puerto de envío declara capacidades que el servicio verifica en la vista
previa; Garmin traduce avance manual a OPEN. Fuerza Garmin sigue pendiente.
[Contrato de pasos V2](RUNNING_STEPS_V2.md).
[Contrato y límites](WORKOUT_EDITOR_SHARED_2026_10_22.md).

## Envío común de carrera · INT-007 · 22/10/2026

Dominio y servicio de aplicación en `device_training` del servidor, con puertos
de cuenta, cifrado, persistencia y envío; Garmin implementa su traducción y HTTP.
La autoridad y revisión proceden de la cita y receta publicadas, no del cliente.
Alumno y preparador con MFA consumen el mismo endpoint; el secreto pertenece al
alumno y no se expone a Trainer. Primera UI en Perfil del deportista. Recibos
persistentes, lease compartido con revocación y hechos confirmados evitan
duplicar POST inciertos. Migración y función aplicadas solo en Dev, pruebas y CI
correctas. Primera entrega, recepción e inicio en fēnix 8 acreditados desde
iPhone; el 23/10 se acredita una carrera real con pasos, recuperaciones y avisos.
Enfriamiento hasta Lap y umbrales medidos por separado conservan prueba pendiente.
[Contrato y límites](DEVICE_GARMIN_TRAINING.md).

## Conexión directa Garmin por cuenta · INT-005 · 22/10/2026

`device_connections` separa dominio/puerto, adaptador Supabase y Cubit/página;
la composición añade solo `/profile/garmin` y su entrada dentro de Perfil. Se
conserva la navegación de TRN-025 y no se importa código de Trainer. El servicio
Edge coordina puertos de proveedor, persistencia y cifrado; HTTP/Auth y AES-GCM
son adaptadores. Tokens/verifier no llegan al cliente, a las entidades deportivas
ni al historial de Salud. La RPC solo permite backend, exige sesión y acceso
efectivo, y usa generación, consumo único y leases para evitar callbacks tardíos
o dos revocaciones simultáneas. Salud permanece Free conforme a INT-006.
Implementación y pruebas locales/SQL con ROLLBACK comprobadas. Tras autorización,
migración aplicada, handlers publicados y secretos configurados solo en Dev.
Conexión real con ambos permisos, tokens cifrados e intento consumido comprobada;
retirada real y limpieza de grant/identidad/permisos también acreditadas desde
navegador. Recepción de actividades pendiente; el primer envío se acredita en
INT-007. [Contrato y límites](DEVICE_GARMIN_CONNECT.md).

## Navegación profesional del alumno · TRN-025 · 22/10/2026

El shell mantiene cuatro ramas generales y una profesional condicional. Perfil
conserva `/profile` como ruta del navegador raíz, con retorno a la pantalla de
origen. Se conservan sus rutas de preferencias, vínculo e historial de Salud.
`StudentNavigationEntry` mantiene un resumen por identidad con las consultas
existentes de avisos/vínculos, sin endpoints ni permisos nuevos. Compartir ese
resumen evita cargar el mismo feed para la campana y la tarjeta de Inicio.
Los refrescos simultáneos se agrupan; una lectura nueva del hub prevalece sobre
una respuesta antigua y un cambio de cuenta invalida el estado anterior.
Renovar la sesión no desmonta las ramas ni elimina filtros de Evolución.
[Contrato y límites](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md).

## Continuidad profesional y avisos · TRN-022 · 21/10/2026

Trainer conecta el mismo binding de recuperación de ADMIN mediante sus propias
RPC con MFA, propietario esperado, CAS y recibos. El editor proyecta la receta
una sola vez; SQL valida esa intención con el motor profesional existente y
conserva el estado crudo para recuperar, sin afirmar equivalencia semántica entre
ambos. No conecta todavía trabajos hijos ni adapta pautas con este contrato.

La app del deportista consume `StudentNoticeRepository` mediante un adaptador
por identidad. Triggers del recurso generan avisos mínimos en la misma
transacción; la resolución vuelve a comprobar propiedad y vigencia. No se copian
mensajes, respuestas ni métricas al aviso. Inicio y rutas reutilizan agenda,
formularios, conversación y técnica; no crean otro ejecutor o historial. El
selector de vídeos es un callback del campo común: consulta la biblioteca
autorizada de cada consumidor sin importar un portal desde otro.
[Contratos](TRAINER_STUDENT_RECOVERY_2026_10_21.md).

## Recuperación opcional de sesiones · ADM-008 · 21/10/2026

`WorkoutEditorWorkBinding` conecta el creador común a persistencia por consumidor.
`WorkoutEditorSnapshot` conserva texto crudo y ramas ocultas; la proyección pura
reutiliza la conversión de receta existente. `EditorWorkCheckpoint` serializa
escrituras y reintentos de programas/sesiones. Intención congelada, revisión
esperada y recibo distinguen guardado de formulario y creación de versión.
ADMIN implementa sus RPC en esquema privado con propietario esperado, MFA y
fachadas invoker. Padre/fase/posición se confirman antes de abrir un hijo; el
servidor protege sus referencias frente a clientes antiguos. Trainer conecta su
adaptador y servidor aparte; sin binding no cambia el recorrido anterior.
[Estado, pruebas y límites](ADMIN_SESSION_RECOVERY_2026_10_21.md).

## Creadores comunes y aplicaciones independientes · TRN-020 · 21/10/2026

Javier ratifica que las mejoras generales de los editores de programas, sesiones
y ejercicios deben servir a ADMIN y Trainer mediante componentes compartidos.
Ambas aplicaciones consumen los paquetes; `trainer_app` no importa `admin_app`
ni recibe sus permisos. Compartir composición no comparte identidad, catálogo,
audiencia ni autorización. Los adaptadores aportan guardado, navegación y
capacidades de su contexto; las RPC y RLS mantienen los límites por recurso.

`workout_core` conserva modelos y reglas de receta; `workout_editor_ui` ofrece
formularios, composición y lectura; `entrena_ui` mantiene presentación común.
Las mejoras transversales se implementan en su pieza responsable y se integran
y verifican en los consumidores afectados. Una función exclusiva se inyecta
desde su aplicación, sin introducir comprobaciones de rol administrativo en el
editor común. El deportista reutiliza las piezas adecuadas con sus contratos y
cuotas personales. No es necesario acabar ADMIN ni copiarlo para ampliar Trainer.
La ampliación profesional sigue en curso; esta ratificación no acredita su cierre.
[Alcance y contratos](TRAINER_OPERATIONAL_WORKFLOW.md).

La ampliación local de TRN-020 mantiene fachadas invoker y autorización por
recurso en `trainer_private`. Agenda editable y revisión usan revisiones
esperadas y recibos inmutables; cambiar una pauta no modifica su orden original.
Grupos, copia y recurrencia finita reutilizan el motor de entrega, con fechas y
destinatarios explícitos y confirmación del conjunto. Formularios y notas tienen
versionado propio; los informes completan sus páginas bajo una huella coherente.
La conversación reutiliza una presentación común inyectada; las notas internas
no se envían al alumno ni entran al CSV. Vídeo comparte transporte/cliente/lector,
manteniendo oficial, demostración privada y técnica de ejecución separados.
Las pruebas deportivas requieren entregas tipadas, sin fabricar ejecuciones de
entrenamiento ni importar historial personal. Dominio/captura de baterías y
eventos de agenda tipados se consumen mediante adaptadores independientes.
Favoritos y recientes usan un puerto puro de `workout_core`, controlador y cliente
compartidos de `workout_editor_ui`, y adaptadores de identidad propios de cada
portal. El esquema `editor_private` separa cuenta/contexto, CAS de favorito y
fecha de selección; ledger por operación y consulta puntual evitan duplicados y
conflictos falsos del snapshot acotado. No almacena medios ni concede permisos.
Las diez migraciones profesionales se han aplicado en Dev y se han revalidado
24 contratos con ROLLBACK sobre el esquema aplicado. La distribución de las
interfaces y la aceptación física se acreditan por separado.

TRN-021 añade persistencia privada de los trabajos de programas sobre los mismos
puerto y controlador guiados. `trainer_private` separa estado incompleto,
recibos inmutables y versión final; la finalización comprueba la proyección del
estado confirmado en la misma transacción que el motor existente. El listado
solo transporta nombre y metadata; recuperar carga el estado completo. La
sesión del transporte queda fijada por petición y las nuevas RPC comprueban el
titular esperado, conservando autorización y MFA en servidor.
[Contrato](TRAINER_PROGRAM_WORK_DRAFTS.md), [identidad](TRAINER_ACCOUNT_REQUESTS.md).

INT-004 conecta `device_health` mediante puertos a la feature de actividades del
deportista, sin importar el laboratorio. El anfitrión compone adaptadores por
cuenta y conserva sus instancias al renovar la sesión. El historial en
`device_private` mantiene namespace por titular/canal, snapshots y recibos,
separado de planificación y ejecución. Sus fachadas públicas invoker delegan en
entradas privadas autorizadas; el bloqueo de Auth precede presupuesto y conexión.
Importar no comparte datos con entrenadores ni confirma un resultado.
[Contrato y límites](DEVICE_RUNNING_HISTORY.md).

## Ejercicios profesionales · TRN-019 · 21/10/2026

Trainer reutiliza `ExerciseForm` con adaptador propio. `exercises.origin=coach`
separa propiedad/cuota profesional de Free/Pro personal. Cada revisión crea otra
fila, con familia/operación en `trainer_private`; sesiones y programas fijan IDs.
RLS y un trigger de referencias impiden copiar ejercicios privados a recetas
ajenas o personales. Imágenes en bucket privado, reserva idempotente y contadores
atómicos. El deportista lee solo la técnica recibida y firma la imagen de su
versión; la biblioteca personal excluye ejercicios profesionales.
[Contrato, límites y distribución](TRAINER_PRIVATE_EXERCISES.md).

## Programas profesionales y composición común · TRN-017 · 21/10/2026

`GuidedProgramEditorPage`, puertos del catálogo y controlador de trabajo pasan a
`workout_editor_ui`. ADMIN inyecta publicación, categorías, sesiones/calentamientos
oficiales y navegación; Trainer inyecta biblioteca, versiones y guardado privado.
No se copia otro montaje de programas. Las recetas profesionales viven en
`trainer_private` y se entregan mediante tandas atómicas sobre las citas de
TRN-016. El alumno consume las sesiones pautadas con el motor existente; la
agenda profesional solo consulta las pautas del propio servicio. Los creadores
tienen guard de salida en GoRouter y el shell conecta las secciones.
[Contrato y límites](TRAINER_PRIVATE_PROGRAMS.md),
[alcance profesional completo](TRAINER_PLATFORM.md).

## Dispositivos y actividades · INT-001/002 · 21/10/2026

Bloque común acordado para deportista, ADMIN y Trainer, comenzando por carrera.
El contrato separa prescripción versionada, observación externa y resultado
confirmado. Dominio puro, puertos de integración y adaptadores nativos/servidor
mantendrán SDK, OAuth y persistencia fuera de las reglas deportivas. Se reutilizan
receta, cita e historial; el proveedor no pasa a ser origen de prescripción.
INT-002 materializa importación y asociación en `device_activity_core`, sin
dependencias de ejecución ni consumo desde las apps. Sus planes son transiciones
inmutables con checkpoints; la atomicidad y autorización reales quedan para el
adaptador de servidor. No cambia módulos profesionales en curso, tablas, RPC,
permisos o composición de las apps. La integración real se contrastará con el
contrato profesional vigente antes de implementar.
[API, invariantes y obligaciones del adaptador](../packages/device_activity_core/README.md).
[Bloque y aislamiento](DEVICE_INTEGRATIONS.md),
[contrato V1](DEVICE_RUNNING_CONTRACT_V1.md) y
[accesos y límites comprobados](DEVICE_PROVIDER_ACCESS_2026_10_21.md).

## Sesiones privadas y resultados profesionales · TRN-016 · 21/10/2026

El portal consume el creador de `workout_editor_ui` mediante su adaptador.
El lector existente de ADMIN pasa a `WorkoutTemplateContent`; ADMIN conserva
su API y pantallas. `trainer_assignments` fija la etapa aceptada y enlaza con
`scheduled_workouts`; se reutilizan ejecución, snapshots, resultados y agenda.
Origen coach y privacidad quedan protegidos también frente al ADMIN ajeno.
Consultar resultados profesionales requiere asignación propia y MFA, sin abrir
el historial global del alumno. [Contrato y pruebas](TRAINER_PRIVATE_WORKOUTS.md).

## Panel profesional: acceso y clientes · TRN-010 · 21/10/2026

`trainer_app/` es una aplicación Flutter web propia publicada en trainer.entrenaop.es
con Dev mediante TRN-011, con primera entrada TOTP y sesión tras recarga comprobadas. Comparte `trainer_access` (contratos/adaptadores) y `entrena_ui`
(identidad y QR TOTP trasladado con adaptadores ADMIN). El acceso profesional
exige AAL2 y factor TOTP verificado en RPC y RLS, sin rol administrativo.
Los resúmenes solo devuelven contraparte de vínculos propios; el gestor comercial
tiene un directorio separado, sin alumnos privados. Los routers y repositorios
descartan identidad anterior; los reintentos conservan la orden original.

Perfil → Mi preparador usa el router raíz y las relaciones existentes. No se
modifican ejecución, agenda ni catálogo; la asignación autorizada sigue pendiente.
Las quince carreras observan bloqueos reales de las migraciones en PostgreSQL
17.6 desechable; el contrato Auth/RLS se prueba aparte en Dev con ROLLBACK.
[Integración, seguridad y límites](TRAINER_PORTAL_2026_10_21.md).

## Papelera de sesiones y purga manual · ADM-004 · 21/10/2026

La ampliación de ADM-003 añade marcas de retirada a recetas oficiales y una RPC
de purga que comprueba lote, propiedad y referencias antes de DELETE. El cliente
no puede borrar recetas oficiales directamente; sus RPC de autoría conservan
el contrato anterior. Las marcas privadas de recursos purgados cierran URLs,
historial y guardados JSON obsoletos. No se modifican ejecutores ni algoritmos.
[Contrato, seguridad y pruebas](ADMIN_TRASH_DELETION_2026_10_21.md).

## Papelera de programas · ADM-003 · 21/10/2026

`guided_programs.trashed_at` agrupa la retirada reversible de una familia mediante
el bloqueo de autoría existente. El CHECK excluye publicación en papelera y los
triggers cierran guardado/publicación/portadas y trabajos vinculados obsoletos.
Las RPC con admin/MFA recuperan el lote exacto sin clonar ni publicar; los trabajos
privados conservan propiedad y usan revisión nueva al descartar/recuperar.
ADMIN añade un repositorio acotado y ruta `/guided-programs/trash` bajo el guard
existente. La retirada y recuperación no hacen DELETE; ADM-004 añade la purga
manual protegida. No cambia ejecutores ni derechos comerciales.
[Contrato, bloqueos y validación](ADMIN_PROGRAM_TRASH_2026_10_21.md).

## Operaciones de ADMIN · ADM-001 · 20/10/2026

`AdminOperationsRepository` centraliza historial, calidad, soporte y diagnóstico;
las rutas reutilizan el guard administrativo. El adaptador consulta seis RPC
protegidas y el manifiesto público del mismo origen. `admin_ops_private` mantiene
instantáneas oficiales por transacción y recuperaciones con UUID idempotente,
RLS sin acceso directo y funciones con `search_path` vacío. Los guardados actuales
reconstruyen borradores independientes. Soporte requiere además el responsable
comercial; recetas personales y permisos profesionales quedan fuera.
La calidad distingue errores, campos pendientes y borradores; consulta portadas
por familia y abre los editores existentes. El sistema informa despliegue y
acceso puntual. ADM-002 añade tres tablas privadas con RLS para recibos y códigos
de errores, RPC con guard administrativo/MFA y captura Flutter sin mensajes ni
formularios. GitHub ejecuta exportación SQL/Storage cifrada y ensayo en un
contenedor sin red. El inventario gestionado de roles complementa el dump oficial
sin contraseñas y solo prepara roles ausentes del contenedor. Los ensayos ficticio
y real pasan, la interfaz está desplegada y la recogida real funciona con token
limitado a Dev. La primera copia cifrada está almacenada y su recibo `verified`
contrastado el 21/10, con siete días de retención y ensayo real aislado. Un job
separado tras despliegue limita los ZIP ADMIN a cinco recientes y protege la
revisión publicada frente a esa limpieza; solo ese job tiene `actions: write`,
sin credenciales de Supabase/Hostinger. No hay restauración remota automatizada.
[Contrato, seguridad y límites](ADMIN_OPERATIONS_2026_10_20.md).
[Contrato de copias y errores](DEV_RECOVERY_2026_10_20.md).

## Autoría conjunta en ADMIN · UI-062 · 20/10/2026

`GuidedSessionWorkspace` abre directamente el adaptador ADMIN de `WorkoutEditorPage`,
con guard local y sin otro router ni copia del creador. El trabajo del programa
se conserva antes de abrir y al enlazar el
ID guardado. Si el enlace falla, su reintento usa ese ID sin crear otra sesión.
La presentación elegida es el Dialog existente sobre el programa, que sigue
montado y conserva su ruta. El creador `embedded` no añade Scaffold ni scroll
propio: la ventana aporta un desplazamiento y cabecera fija. Las tarjetas del
programa reutilizan `AdminWorkoutContent` para leer la receta sin abrir otra vista.
Las lecturas se reutilizan por ID dentro del montaje y se invalidan al guardar
o al volver del catálogo de sesiones;
el error permite reintentar. Calentamiento/visibilidad/descansos son desplegables
con valores conservados en los campos del programa.
El guard local protege el cierre; PopScope delega atrás en esa comprobación. El
programa bloquea navegación y edición mientras la ventana está abierta. Las rutas
independientes y todos los contratos de receta mantienen su composición actual.

`save_guided_program` admite sesiones oficiales generales en borrador o
publicadas. `set_guided_program_status` bloquea familia, programa y recetas y
publica el conjunto en una transacción con los permisos existentes. La edición
de borradores conserva ID, versión y elección editorial y sustituye la receta
validada; una publicación conserva su receta y genera otra versión al editar.
No hay tablas nuevas, relajación de RLS ni cambios de cuotas o ejecutores.
[Contrato y límites](PROGRAM_AUTHORING_WORKSPACE_2026_10_20.md).

## Cuota de programas guiados y pausa · COM-019 · 20/10/2026

`guided_program_follows.paused_at` distingue pausa de los estados terminales.
Las tablas continúan sin escritura directa del cliente. Las RPC autenticadas
`get_my_guided_program_access`, `set_guided_program_paused` y
`follow_guided_program` consultan `has_pro_access` y comprueban una plaza activa
en Free al iniciar/reanudar; Pro no tiene esta cuota. Inicio, pausa, reanudación,
avance y abandono usan el bloqueo transaccional existente por usuario antes de
bloquear el seguimiento. El contador usa un índice parcial sobre seguimientos
no terminales sin pausa. Se conserva el índice único de no terminales, incluido
el pausado, por usuario y versión.

No se cambia fase, historial ni vigencia de suscripción al pausar. COM-020
retira la excepción que permitía continuar con varios tras caducar Pro: antes
de nuevos inicios o avances se exige elegir una sola plaza si Free supera uno.
`keep_free_guided_program` conserva el seguimiento elegido y pausa los otros
en la misma transacción, comprobando propiedad y ausencia de sesiones abiertas
en los programas que pausa. Una renovación Pro durante el diálogo no pausa nada.
No se necesita un cron ni webhook para impedir uso simultáneo: se consultan
los derechos actuales en cada operación protegida. Los reintentos de sesiones
ya iniciadas y su finalización siguen disponibles. Inicio y avance rechazan un seguimiento pausado;
los reintentos de operaciones ya registradas conservan su resultado original.
El repositorio traduce únicamente el código comercial estable a la invitación
Pro; Flutter no concede derechos ni resuelve la cuota. Inicio excluye pausados,
el catálogo de iniciados los conserva y la ficha permite retomarlos.
[Contrato y pruebas](PROGRAMAS_GUIADOS.md).

## Presentación Compacto compartida · UI-059 · 19/10/2026

`EntrenaTheme` aplica el lenguaje de formularios a ambas apps. No hay temas de
entrada locales que restituyan los contornos anteriores. En `workout_editor_ui`,
`CompactFieldLayout` dispone etiqueta y selector en línea o en columna;
`ResponsiveFieldGroup` admite 1/2/3/4 columnas según sus parámetros y espacio.
Fuerza calcula un ancho mínimo desde etiquetas/valores y limita el grupo a 520 px;
carrera conserva dos columnas como máximo y pasa a una cuando lo necesita.
No se añaden dependencias, controladores paralelos ni otro creador. Los
contenedores personal, carrera y ADMIN conservan estado, callbacks, guardado y
reglas propias. `EntrenaInputPolicy` permanece por encima de sus navegadores.
[Matriz y límites de aceptación](COMPACT_FORMS_2026_10_19.md).

## Política común de entrada · UI-057 · 19/10/2026

`EntrenaInputPolicy`, en `entrena_ui`, envuelve el Navigator de deportista y
ADMIN mediante el builder de MaterialApp. Sobrescribe la acción de toque
exterior de EditableText, conserva el grupo de campo/accesorios y retira el
teclado nativo al perder el foco de edición. ScrollConfiguration aplica cierre
al desplazar páginas sin interceptar los gestos de selección o de una nota.
No incorpora estado deportivo, repositorios ni navegación propia.

`ResponsiveFieldGroup`, en `workout_editor_ui`, distribuye campos con el mismo
ancho y pasa a una columna cuando el ancho/escala de texto lo requiere. Conserva
los controladores, callbacks y contratos numéricos de cada editor. La verificación
incluye los dos consumidores de estos paquetes, sin añadir dependencias.
[Alcance y límites](UI_POLISH_2026_10_19.md).

## Marco administrativo local · UI-052 · 19/10/2026

`admin_app/` organiza las rutas existentes dentro de un `ShellRoute`, con
columna lateral en escritorio y menú desplazable en pantallas estrechas o texto
ampliado. El login queda fuera. La interfaz agrupa Contenido, Preparación
deportiva, Gestión y Herramientas; `/programs` conserva su URL y se presenta
como Preparaciones, separada de Programas guiados. Los dos laboratorios de
simulación tienen acceso desde Herramientas, sin persistir datos deportivos.

El marco pertenece a presentación: conserva repositorios, comprobaciones por
ruta, RPC/RLS, aislamiento por identidad y guards de salida. El permiso
comercial específico decide la entrada Cuentas y Pro sin bloquear autoría ante
un fallo de su consulta. No añade paquetes, infraestructura ni extracción de
componentes para entrenadores. Ver [inventario, validación y límites](ADMIN_NAVIGATION_2026_10_19.md).
El guardado, publicación y lectura en la biblioteca del deportista se comprueban
con la cuenta de Javier en Dev. UI-055 conecta la autoría contextual de sesiones
y calentamientos usando los mismos editores y repositorios. Los resultados de
navegación pueden devolver opcionalmente el ID guardado; los demás consumidores
conservan sus booleanos. La revisión bloquea salidas mientras escribe y espera
el frame de cierre de una página hija antes de encadenar otro regreso con guards
asíncronos. UI-056 añade un repositorio de trabajo administrativo independiente
del contenido validado: `admin_guided_work_drafts`, RLS por propietario y
permiso administrativo vigente, revisión optimista y RPC de finalización que
compone el guardado existente y su resultado en una transacción. Conserva texto
incompleto y referencias pendientes; serializa reintentos tras respuestas
ambiguas. La URL lleva la identidad de trabajo y el catálogo permite retomarlo.
No modifica los contratos compartidos con el deportista.
[Contrato, verificación y límites](ADMIN_DRAFT_RECOVERY_2026_10_19.md).

## Selección de carrera v6 · PLAN-026 · 16/10/2026

El adaptador existente `calculate_running_week_constrained` usa
`running_plan_v6` para propuestas nuevas y reconoce evidencia v1–v6. V5 y sus
constructores/catálogos se conservan. No se reescriben decisiones publicadas ni
se añade otro planificador en Flutter o en el coordinador de fuerza.

El helper puro y privado `running_dose_evidence_v6` contrasta ejecuciones reales
con una receta actual de igual familia y escalón. La dosis conserva las muestras
que justifican progresar. El selector comprueba el encaje de calidad antes de
ampliar frecuencia o reservar una pareja y busca un hueco posterior ya elegido
antes de volver al formato anterior. Se conservan tiempo, recuperación,
ejecutor, controles y límites del coordinador. No hay tablas, dependencias ni
permisos nuevos. `running_previous_evidence_v6` normaliza la rotación si un
control sustituyó la única calidad: el test no acredita esa práctica. Se audita
como `running_control_evidence_v1`, sin modificar la política pura ni el pasado.
Contrato y evidencia en
[MOTOR_CARRERA_2K_V6.md](MOTOR_CARRERA_2K_V6.md).

## Controles por necesidad de información · STR-041 · 16/10/2026

La propuesta normal v4 y su colocación se mantienen separadas de
`apply_adaptive_protocol_controls_v1`. La decisión pura usa necesidad, respuesta,
fase y horizonte; los helpers privados leen evidencia del propietario y el
postprocesador sustituye bloques sin crear días ni superar presupuesto. El coste
compartido se recalcula al adelantar un control respecto a un rodaje. La guarda
de recuperación aplaza máximos durante reducción global/reentrada o revisión
real de datos/esfuerzo, sin rehacer las sesiones ordinarias.

El control conserva metadatos en la dosis o prescripción de carrera. Un resultado
de rendimiento se consulta desde su ejecución cerrada; 2 km reutiliza la tabla de
controles con un vínculo único a la serie de origen. Ese origen se valida también
al insertar, se corrige sin duplicados y una invalidación impide reutilizarlo.
No se crean tablas, derechos ni evaluaciones oficiales. La excepción al CHECK de
registro de carrera se limita al contrato tipado del control de 2 km; los tramos
ordinarios mantienen tiempo/distancia obligatorios. El JSON conserva el dato y
sus condiciones; no se inventa distancia para un intento no confirmado.

El adaptador excluye máximos de la comparación de series ordinarias y observa
continuidad sin renovar salud. Núcleo v5, catálogos y constructores de sesiones
ordinarias de carrera permanecen intactos. La interfaz presenta fecha, propósito,
techo explícito y resultado real, usando los modelos y repositorios existentes;
no agenda ni decide progresiones. Contrato en
[CONTROLES_ADAPTATIVOS.md](CONTROLES_ADAPTATIVOS.md).

## Continuidad por movimiento y evidencia de metas · STR-040 · 16/10/2026

El coordinador v4 utiliza `performance_coordinate_progression_v3` para conservar
incrementos ya limitados por estrategia, y el colocador mantiene tiempo,
recuperación y coste compartido. La comparación pura de trabajo isométrico
permite conservar dosis/frecuencia en una transición compatible sin transferir
capacidad a otra variante. `running_capacity_observed_v1` comprueba propietario,
datos y salud; entrega capacidad declarada, observada y margen de ensayo al
adaptador. `running_plan_v5` conserva exactamente su cuerpo instalado original.

Recetas y observaciones de apoyos v2 añaden plancha alta por duración/RPE y
excluyen dead bug de nuevas selecciones, preservando validación e históricos v1.
`performance_goal_reviews_v1` contrasta metas con marcas completas compatibles;
su prioridad solo desempata después de las prioridades deportivas existentes.
Los helpers de datos son privados y verifican el propietario; los dos helpers
puros de receta/validación solo exponen política estática al usuario autenticado.
No se crean tablas ni dependencias. Flutter presenta la instantánea en un panel
independiente y reconoce la práctica v2 en el formulario existente; no decide
dosis, fases ni controles. Contrato y límites en
[PROGRAMA_ADAPTATIVO.md](PROGRAMA_ADAPTATIVO.md).

## Entrada autónoma de apoyos · STR-039 · 16/10/2026

El coordinador añade candidatos mediante recetas deportivas explícitas y busca
evidencia reciente del propietario. Una propuesta puede contener una referencia
prospectiva: calcular no la persiste y publicar solo guarda las de los bloques
realmente colocados. `guided_pending` distingue familiarización de capacidad
acreditada; el resultado conserva procedencia y se reutiliza en publicaciones
posteriores con las estrategias existentes. Se preservan todos los vínculos
cuando una tarea cubre varios objetivos. Corregir el origen o retirar una
variante se respeta en la selección; la interfaz no presenta referencias
pendientes o invalidadas como marcas medidas.

Se reutilizan tablas, repositorios, ejecución y registro existentes. La excepción
de kilos desconocidos solo admite recetas versionadas de familiarización;
prescripciones ordinarias conservan su validación. Los helpers que leen o
escriben datos son privados y comprueban propiedad; Flutter explica y registra.
Sin dependencias nuevas ni cambios en carrera v5. Contrato y comprobaciones en
[PROGRAMA_ADAPTATIVO.md](PROGRAMA_ADAPTATIVO.md).

## Frecuencia por estímulo y dosis por exposición · STR-038 · 16/10/2026

Rendimiento v5 conserva el núcleo v3 y amplía la frecuencia con una política
pura por estímulo. El selector y repartidor v4 no limitan a dos rondas; el
coordinador compara las distribuciones y conserva `exposure_doses` e índices.
Los bloques publicados reutilizan las tablas/prescripciones existentes, cada
uno con su dosis. Claves de objetivos cubiertos evitan duplicar trabajo compartido
y conservan la relación de su apoyo. No se añaden tablas, dependencias ni reglas
deportivas en Flutter. Carrera v5 permanece intacta. Se resuelven las consultas
ambiguas de alta/selección de accesorios y se conserva su autorización previa.
Contrato y límites en [PROGRAMA_ADAPTATIVO.md](PROGRAMA_ADAPTATIVO.md).

## Frecuencia observada · STR-037 · 16/10/2026

`performance_task_v4` envuelve las estrategias v3 con una política pura de
frecuencia. El coordinador compara redistribución y alternativa de una exposición,
persiste la frecuencia entregada y conserva los contratos de publicación.
`running_context_observed_v1` proyecta carga del propietario sin escribir contexto;
el adaptador y el repositorio usan esa proyección. Carrera v5 permanece intacta.
El componente compartido de disponibilidad solo edita huecos, calendario y minutos;
la autoridad deportiva sigue en PostgreSQL. Contrato y límites en
[PROGRAMA_ADAPTATIVO.md](PROGRAMA_ADAPTATIVO.md).

## Evidencia adaptativa · STR-036 · 16/10/2026

El repositorio de entrenamientos captura el instante de cierre y su offset
local antes del envío; la cola los conserva en cada reintento. Dos RPC observados
validan propietario/reloj y serializan el cierre antes de sus recibos y de los
disparadores de continuación. Los RPC anteriores conservan compatibilidad.
SQL separa estado global y evidencia por bloque, y usa realización para carga
reciente/recuperación. El coordinador compara reservas compartidas con coste
exacto; su caché solo vive durante una llamada y reutiliza consultas con las
mismas restricciones. Carrera v5 y rendimiento v3 conservan la selección
deportiva, con las reparaciones documentadas de interpretación y calibración.
No se trasladan reglas deportivas a widgets ni se reescriben decisiones previas.
Contrato, validación y límites en [PROGRAMA_ADAPTATIVO.md](PROGRAMA_ADAPTATIVO.md)
y [la auditoría](AUDITORIA_ADAPTATIVA_2026_10_16.md).

## Entorno de Codex Cloud · DEV-003 · 14/10/2026

Javier autoriza un entorno privado para el único repositorio EntrenaOP, con
SDK fijado y resolución de los dos lockfiles de app/admin. La configuración
y las cachés viven en el entorno, separados del checkout de cada tarea.
Las pruebas utilizan fixtures locales y no requieren credenciales ni acceso
a Supabase o RevenueCat. El Mac conserva las comprobaciones nativas de iPhone.
La preparación no cambia contratos de producto, datos, despliegues ni DEV-002.
SDK, lockfiles, análisis y pruebas comprobados; entorno privado publicado.
Estado real, comandos y límites en [CLOUD_DEVELOPMENT.md](CLOUD_DEVELOPMENT.md).

## Fotos accesorias de la vista de sesión · UI-030 · 14/10/2026

`WorkoutPreviewCubit` reutiliza `GetExerciseByIdUseCase` para resolver las
miniaturas de los identificadores únicos de la plantilla. El repositorio
existente conserva la resolución pública/firmada y los permisos del recurso.
Las consultas son accesorias, en grupos de cuatro con diez segundos de límite
por respuesta: no retrasan `ready` ni el inicio de una ejecución. No se
consulta el catálogo completo ni se añade acceso a Supabase desde widgets.

Las URLs permanecen en `WorkoutPreviewState`, sin cambiar `WorkoutTemplate`,
los modelos compartidos ni las instantáneas de ejecución. Respuestas antiguas
o posteriores al cierre del Cubit no publican estado. Una foto tardía conserva
el estado de inicio/error y `executionId`; `BlocConsumer.listenWhen` navega
con `go_router` solo al cambiar ese identificador, evitando abrir dos veces
el ejecutor. `Scaffold.bottomNavigationBar` reserva la acción fija, con área
segura y sin tapar el listado. La vista sigue siendo declarativa y sin reglas
de negocio. No cambian SQL, permisos, entrenamiento ni dependencias.

## Entrada temporal compartida · UI-029 · 14/10/2026

`DurationInputFormatter` de `workout_editor_ui` presenta relojes con minutos
y segundos de dos cifras y añade separadores al escribir dígitos. La opción
`allowFraction` se utiliza en mediciones decimales, no en descansos enteros.
`formatDurationSeconds` convierte valores precargados desde sus unidades reales;
no se aplica la máscara abreviada a valores persistidos. Las páginas convierten
el texto a segundos/milisegundos mediante los contratos actuales antes de
evaluar o guardar. `StrengthSetFields` conserva los callbacks existentes en
segundos para los consumidores que ya esperaban ese formato. No se trasladan
reglas deportivas, permisos ni acceso a datos al formateador.

## Directorio administrativo y responsable único · COM-017 · 13/10/2026

`commercial_access_settings.account_manager_user_id` identifica al único
responsable de cuentas. Es privado, nullable por defecto y con FK a Auth;
borrar esa identidad cierra el acceso. `can_manage_pro_accounts` exige sesión,
`is_admin` e identidad coincidente. Es distinto del permiso para editar contenido
y no se concede desde Flutter. Dev configura al administrador existente de Javier.

`admin_list_pro_accounts` comprueba ese permiso antes de consultar Auth, une
solo usuarios con perfil y devuelve correo, UUID, Free/Pro y fuentes activas.
Su consulta por cursor UUID evita offsets crecientes: 25 filas desde el cliente,
máximo 50 en servidor y una fila adicional para decidir continuidad. El resumen
no calcula recuentos de ejercicios/sesiones ni lee metadata privada. La búsqueda
es parcial literal por correo; no utiliza comodines SQL ni devuelve un total global.
El orden estable es por UUID, sin prometer orden alfabético o antigüedad.

La ficha reconsulta por correo y contrasta el UUID seleccionado, evitando abrir
otra identidad si el correo cambia de dueño. Volver conserva página y búsqueda
y actualiza la lista. Rechazar permiso retira los datos visibles. Portada y ruta
consultan la capacidad específica; lista, ficha, regalos y rutas RPC antiguas
la vuelven a comprobar en PostgreSQL. No se alteran compras, RLS de recursos
del deportista ni permisos de contenido. Dev tiene 141 migraciones coincidentes;
producción no se despliega ni configura.

## Compras de prueba y conciliación · COM-013 · 13/10/2026

`ProPurchaseRepository` separa dominio y proveedor. La adaptación de RevenueCat
serializa identidad/catálogo/compra/restauración, utiliza el UUID autenticado y
descarta respuestas si cambia la cuenta. El Cubit diferencia operación, compra
pendiente y acceso confirmado; una confirmación pendiente impide repetir compra.
Test Store solo se configura en móvil debug Dev; el SDK no autoriza Pro.

COM-018 añade confirmación limitada después de compra o recibo ya activo:
tres consultas como máximo, seis segundos entre ellas y timeout de doce segundos
por respuesta. Respeta la cadencia de conciliación del servidor de cinco segundos.
Free o fallo temporal no disparan otra compra ni conceden Pro local; al agotar
mantiene pendiente. Cada espera conserva y revalida la identidad de la operación.
Restaurar y comprobar explícitamente siguen consultando servidor sin comprar.
Los periodos SANDBOX muestran hora local y se explican sin alterar la fecha canónica.

`revenuecat-sync` comprueba el JWT contra Auth y que coincida la cuenta esperada;
`revenuecat-webhook` exige un Bearer específico, app y entorno. Ambas consultan
el estado canónico con la clave privada en servidor. `verify_jwt=false` evita
la comprobación de JWT legado de la plataforma, pero no elimina estas
autenticaciones obligatorias dentro de las funciones.

La migración preparada registra estado por cuenta, vigencia, entorno y eventos
idempotentes; sus RPC de escritura solo permiten `service_role`. El reloj del
servidor combina compras vigentes y concesiones manuales sin mezclarlas.
Las escrituras serializan el perfil y rechazan instantáneas anteriores. Cancelar
no adelanta la caducidad; una gracia requiere fecha explícita del proveedor.
La migración empieza deshabilitada. Tras la autorización específica de Javier,
se despliega en Dev junto con ambas funciones y se habilita SANDBOX. Las claves
privadas quedan solo en el servidor; el cliente utiliza la clave pública Test
Store en configuración local ignorada. Una transacción simulada del proveedor
verifica webhook, consulta canónica y escritura del estado; las pruebas SQL se
repiten con ROLLBACK y las 139 migraciones coinciden. La interfaz nativa completa
sigue pendiente. Producción y los algoritmos se conservan.

## Derechos y cuotas Free/Pro · COM-008 · 10/10/2026

`pro_access_grants` registra propietario, origen de prueba, vigencia, actor y
motivo de concesión/retirada. RLS permite consultar concesiones propias; los
clientes no tienen permisos de escritura, ni siquiera por ser administradores.
`get_my_pro_access()` resuelve acceso y recuentos mediante `auth.uid()` y el reloj
del servidor. No utiliza `profiles.role`, metadata editable o preferencias locales.
Un fallo de consulta se presenta como error y nunca como una cuenta Free.

COM-016 (13/10) agrega `pro_gift_grants`, privado para los clientes, con fecha
final opcional y auditoría de concesión/retirada. `has_pro_access` y la ficha
combinan regalos, concesiones anteriores y compras vigentes. Solo el origen
`administrative_gift` acepta fecha final nula en Flutter; las compras siguen
requiriendo vigencia. La comprobación comercial permanece en PostgreSQL.

`admin_find_pro_account` comprueba `can_manage_pro_accounts()` (COM-017) y resuelve correo exacto contra
Auth. `admin_set_free_pro_access` vuelve a comprobar ese permiso, exige motivo
y la habilitación `gift_management_enabled` (cerrada por defecto), serializa el
perfil y registra el actor autenticado. Retirar acceso gratuito revoca regalos
y las concesiones manuales anteriores; no escribe `revenuecat_pro_state`.
El helper de ficha no es ejecutable por clientes. La ficha distingue ambas
fuentes aunque un regalo indefinido sea el acceso dominante. Cuentas y Pro
usa `/accounts`; la ruta anterior redirige. Dev tiene la gestión habilitada y
140 migraciones coincidentes en la comprobación de COM-016, ampliadas a 141
por COM-017; producción no se despliega ni activa. Las betas
anteriores deben actualizarse antes de utilizar regalos sin fecha final.

Los triggers cuentan 8 ejercicios propios y 4 familias personales no archivadas
en Free y toman un candado de perfil para serializar nuevas plazas. El creador
de revisiones fija un contexto interno que el trigger valida contra una familia
propia existente y vincula a esa familia antes del recuento; no omite la cuota.
El creador administrativo comprueba su permiso y fija un contexto interno para
que sus filas nazcan oficiales, privadas y en borrador, sin contar como personales.
Ninguno de esos contextos es un parámetro de una RPC accesible desde Flutter.

Catorce entradas de cálculo/publicación conservan sus motores privados y
comprueban propiedad activa antes del derecho Pro. Sus bases no son ejecutables
por clientes. `advance_adaptive_program` deja de generar sin derecho, sin alterar
decisiones, sesiones o la intención de continuidad guardada. El resumen presenta
la continuidad automática como pausada por acceso; los programas terminados y
las pausas elegidas por el usuario conservan su estado y motivo. Recuperar Pro
permite continuar el programa anterior al refrescar, sin iniciar otra preparación
automáticamente.

Flutter consulta mediante `ProAccessRepository`; la URL directa del programa
usa una guarda y las RPC mantienen la protección final. Mi suscripción permite
actualizar la instantánea y el acceso se reconsulta al volver del segundo plano.
Las cuentas se separan y el repositorio rechaza respuestas de una identidad
anterior. No hay SDK ni eventos/recibos de tienda aún.
[Recorrido de pruebas y límites](PRO_LAUNCH.md).

## Interfaz Pro · COM-006 · 10/10/2026

`features/pro` contiene oferta de lanzamiento, contexto de presentación,
descubrimiento, ejemplo y pantallas de oferta/suscripción. Las rutas `/pro`,
`/pro/example` y `/pro/subscription` usan las páginas Material existentes y la
autenticación global; `push/pop` conserva el origen. La modalidad elegida es
estado efímero de presentación, no un derecho comercial. No se interpreta
`role` como suscripción ni se guarda una concesión Pro local.

La primera fase COM-006 mantuvo los accesos de desarrollo a programas y
deshabilitó compras/restauración, sin SDK, migraciones ni permisos nuevos.
COM-008 añade los derechos y la protección de servidor descritos arriba. La
fase siguiente debe conectar productos/eventos de tienda antes de habilitar ventas.
[Contrato y límites de la entrega](PRO_LAUNCH.md).

## Descarte confirmado de una sesión en curso · UI-022 · 09/10/2026

`discard_workout_execution(uuid,text)` valida cuenta, propiedad, confirmación y
estado en servidor. Bloquea los recursos, restaura la cita a `planned` con
ejecución nula y elimina la ejecución y sus resultados dependientes. Conserva
la cita, plantilla, preparación y pauta; rechaza resultados ya cerrados.
La tabla privada de descartes retiene únicamente identificadores y fecha para
repetir peticiones y acreditar el descarte de colas tardías de la misma cuenta.
No concede borrado directo ni lectura de esa tabla al cliente.

El repositorio requiere confirmación remota antes de limpiar la cola propia;
no encola el descarte ni sincroniza previamente los datos descartables. Una
mutación tardía fallida se retira solo si la RPC de consulta acredita ese
recurso descartado para la cuenta actual. El cubit conserva la sesión/borrador
ante error y limpia temporizadores al confirmar. La navegación mantiene el
guard y `go_router`. Migración `20261009000000`, solo desarrollo: 134
coincidentes y tres pruebas SQL transaccionales con `ROLLBACK` correctas.
[Contrato completo y límites](UX_REVIEW_2026_10_09.md).

## Retorno a la propuesta y contexto común · UI-021 · 08/10/2026

El repositorio de entrenamiento consulta la ejecución `in_progress` de la cuenta
actual en `scheduled_workouts`, con filtro explícito de usuario incluso si también
es administrador. Usa el contrato de lectura/RLS existente y no limita semana o
preparación, porque cualquiera puede bloquear la activación. La presentación
abre su ID mediante `go_router.push` y al volver recarga datos y propuesta sin
reinicializar el asistente. Flutter orienta; el servidor sigue validando la
activación. Mi plan resume el contexto de cuenta existente, sin otra persistencia
ni reglas de prescripción en el widget. Análisis y pruebas de app correctos;
133 migraciones coincidentes en desarrollo, sin cambios SQL.
[Contrato, recorrido y límites](PLAN_COHERENCE_2026_10_08.md).

## Portadas editoriales · UI-006 · 06/10/2026

Ampliación PRG-004 del 18/10/2026: `EntrenaProgramCard` comparte la composición
de Preparaciones y Programas en Inicio/Biblioteca, sin alterar las tarjetas de
sesiones. El editor y el adaptador de portadas de ADMIN se trasladan a
`features/editorial_covers/`; el mismo repositorio selecciona el recurso y
reutiliza optimización, subida, revisión y limpieza. El proveedor de caché pasa
a `core/presentation/images/editorial_cover_provider.dart` conservando su
comportamiento web/móvil. `EditorialCover` es un valor puro compartido.

PRG-006 elimina la variante cuadrada y su selector administrativo: el componente
editorial tiene una sola composición compacta y altura según contenido. Los
adaptadores de Inicio/Biblioteca limitan el ancho, sin imponer otro reparto
vertical. Se conserva el contrato de imágenes y encuadres.

`guided_program_covers` añade una portada por raíz de familia con FK a la primera
versión. La RPC administrativa y las políticas amplían el bucket existente con
el prefijo `guided`, protegiendo las imágenes vigentes de ambos recursos.
La lectura resuelve por lote las familias de cada página o resumen. La portada
se mantiene fuera del JSON prescriptivo; un cambio visual no crea una versión
deportiva ni modifica el historial. Migración `20261018073544`, aplicada solo en
desarrollo. Contrato y pruebas en `PROGRAMAS_GUIADOS.md`.

La identidad fotográfica es independiente del contenido deportivo publicado.
`preparation_program_covers` enlaza una portada opcional por programa; la RPC
administrativa valida archivos, encuadre y revisión antes de actualizarla.
Storage público usa rutas inmutables y políticas de subida/limpieza administrativas.
No modifica baremos, planificación ni historial. Admin: contrato de dominio →
repositorio Supabase → Storage/RPC; el editor guarda únicamente tras confirmar.
Deportista: datasource resuelve rutas → modelo de programa con portada opcional →
presentación. `entrena_ui` comparte el tratamiento gráfico y `workout_editor_ui`
la optimización de fotografías, sin incorporar Supabase a los paquetes visuales.
Tarjeta y cabecera comparten fotografía pero tienen puntos de interés separados.
`set_admin_program_cover_v2` persiste ambos; la RPC anterior conserva la cabecera
de portadas existentes. La ampliación inicializa el punto de cabecera con el
anterior, sin alterar fotos ni reglas deportivas.
Migraciones `20261006003000` / `20261006004000` / `20261006005000` y pruebas SQL verificadas solo
en desarrollo. Numeración separada del trabajo paralelo; no cambia el SQL aplicado.
Detalles y límites:
[VISUAL_DESIGN.md](VISUAL_DESIGN.md).

## Estrategias y estado de fases v3 · 06/10/2026

`performance_block_v3`, `performance_task_v3` y `performance_select_v3` separan
estado, dosis y elección del repertorio. El coordinador v3 compara alternativas
con/sin apoyos y conserva las guardas comunes; el gestor automático continúa
publicando resultados versionados. Referencias activas únicas por preparación,
objetivo, variante y medición permiten series libres/temporales independientes.
Las RPC validan propiedad; helpers y materializadores nuevos no son públicos.

`AdaptiveProgramPath` traduce la instantánea, sin decidir progresiones.
Presentación separa fase real y previsión e inicia calibración de una variante
sin precargar capacidad. El calentamiento usa instrucciones copiadas al iniciar;
`ActiveWorkoutCubit` omite los pasos mediante las mutaciones/cola existentes.
Carrera v5 y su adaptador quedan sin redefinir. Detalle, generación de migración,
tests y límites: [ESTRATEGIAS_RENDIMIENTO_V3.md](ESTRATEGIAS_RENDIMIENTO_V3.md).

## Selección y pausa de programa · STR-027 · 04/10/2026

El dominio de Flutter incorpora `TrainingScope` en `PreparationTrainingRepository`.
La capa de datos traduce su selección a las RPC; presentación organiza los pasos
pertinentes sin ejecutar progresiones. El servidor conserva selección activa y
borrador por preparación, estado reanudable y un único generador por deportista
mediante índice parcial y bloqueo por perfil. La aceptación revalida propuesta,
pausa otros programas y cancela solo sesiones automáticas sin empezar en una
transacción. El historial y las marcas conservan sus identidades originales.

El coordinador v2.2 (ampliado por v3 el 06/10) excluye familias según la selección activa y conserva tiempo,
agenda y recuperación comunes. Carrera v5 mantiene sus reglas; su adaptador
lee resultados compatibles del usuario entre preparaciones, sin sustituir la
referencia propia. Retomar revisa el calendario actual y las guardas existentes.
Migración `20261004012000` aplicada y verificada solo en desarrollo.
Contratos y límites: [PROGRAMA_ADAPTATIVO.md](PROGRAMA_ADAPTATIVO.md).

## Gestor de programa · STR-023 · 04/10/2026

Tres responsabilidades dentro del servidor: estrategias deportivas, coordinador
de propuestas y ciclo de programa. El gestor no duplica reglas de carrera/fuerza.
`refresh_adaptive_programs` recupera la continuidad de programas propios antes
de consultar las sesiones desde Inicio o agenda. Devuelve estados tipados para
Flutter mediante `PreparationTrainingRepository`; Cubit y el caso de uso de
Inicio esperan esa recuperación antes de leer la agenda. El disparador de cierre
sigue siendo la vía inmediata. No hay selección de modo automático/manual,
ni se ejecuta cálculo deportivo en la pantalla.
Los mensajes de espera por fechas y las revisiones pendientes son datos del
servidor. Contrato y pruebas: [PROGRAMA_ADAPTATIVO.md](PROGRAMA_ADAPTATIVO.md).

## Continuidad de programa · STR-022 · 04/10/2026

`PreparationTrainingRepository` conserva la frontera de Flutter. El servidor
valida fecha/metas, guarda `adaptive_program_states` y publica la siguiente
decisión al cerrar todas las sesiones. Un error al adaptar no revierte el
resultado del entrenamiento. Publicación idempotente y cierre explícito;
las cancelaciones internas de sesiones mixtas no disparan continuidad.
Carrera reutiliza su formulario con disponibilidad común y sus controles de
2 km, incluidos FAS y programas compatibles. El motor v5 no se modifica.
Contrato, verificación y límites: [PROGRAMA_ADAPTATIVO.md](PROGRAMA_ADAPTATIVO.md).

## Coordinación de rendimiento v2.1 · 04/10/2026

PostgreSQL selecciona estímulos/dosis y conserva instantáneas versionadas.
Flutter presenta referencias/decisiones; `workout_core` comparte medición y
esfuerzo. En días mixtos, una plantilla ordena segmentos nativos de carrera y
bloques de rendimiento; ambas familias enlazan la misma sesión. El adaptador
extrae solo tramos y esfuerzo de carrera. `running_plan_v5` conserva sus reglas.
Contrato y límites: [MOTOR_FUERZA_RENDIMIENTO_V2.md](MOTOR_FUERZA_RENDIMIENTO_V2.md).

## Carrera: selección v5 verificada en desarrollo el 01/10/2026

Motor `running_2k_v5` aplicado en **entrenaop-dev**. FAS, Tropa y programas
con prueba vinculada al módulo 2 km usan un único planificador de servidor,
con sus propias marcas y baremos. Reutiliza agenda y ejecutor; no hay IA de
pago ni selector deportivo en Flutter. Incluye objetivos libre/tiempo/margen,
lectura de registros incompletos, contraste del RPE y vuelta gradual tras fatiga.
V3 corrigió encaje de calidad y repetición del foco; v4 añade dosis repartida
al pasar a dos calidades; v5 permite progresar minutos fáciles al mantenerlas.
Recomendaciones de disponibilidad sin modificar la elección.

Verificados 1.573 semanas sintéticas e integración SQL con ROLLBACK. En la
app, prueba del formulario y análisis Flutter limpios; la batería completa de 237
pruebas corresponde al cierre anterior. El visor v3 histórico compara 13 perfiles en seis
horizontes; el comparador controlado de 2/3/4/5 días sigue pendiente. Las simulaciones
no demuestran eficacia deportiva.

**Bloque deportivo todavía abierto. Único siguiente tramo:** incorporar con
prudencia la experiencia de calidad previa al alta; después aclarar el RPE alto
persistente y verificar el recorrido completo. Límites y evidencia en
[`MOTOR_CARRERA_2K_V5.md`](MOTOR_CARRERA_2K_V5.md). La interfaz se verificó por
widgets y el visor en navegador; falta el recorrido completo de la app
recompilada en navegador. Producción no modificada. Esta revisión localizada
no certifica los bloques ajenos ni sustituye su instantánea general anterior.


## Presencia web provisional

`website/` contiene una página HTML estática de presentación y su política de
privacidad. Se publica en el alojamiento PHP/HTML de Hostinger, con
`entrenaop.es` como dominio, de forma independiente y sin desplegar la
aplicación Flutter del deportista ni `admin_app/`.
La web describe el proyecto en desarrollo; no ofrece inicio de sesión ni
integración con Garmin.
Los archivos publicados están en `website/dist/` y en `public_html/` del sitio
EntrenaOP de Hostinger. La antigua publicación en Sites permanece privada como
copia de respaldo; su dominio personalizado está desvinculado. El manifiesto
`website/.openai/hosting.json` corresponde únicamente a esa copia antigua.

La visión acordada para la web pública es que sirva de puerta de entrada a la
aplicación del deportista y a espacios diferenciados para administración y
entrenadores. Podrán tener despliegues independientes y enlazarse desde la web
principal bajo el mismo dominio. La app del deportista ya tiene destino web y
`admin_app/` es una aplicación Flutter web separada. WEB-005 publica su acceso
en `admin.entrenaop.es`, con carpeta propia de Hostinger y Supabase Dev;
el acceso HTTPS está publicado y contrastado en Chrome y navegador integrado.
Javier completa la entrada remota con Microsoft Authenticator y se comprueban
los catálogos autenticados contra Dev.
El acceso usa la misma identidad Dev del deportista, con contraseña compartida
y segundo factor para las facultades administrativas. El requisito persistente
de MFA se activa al verificar el autenticador y se aplica desde `is_admin()`;
la interfaz no puede retirarlo. TRN-010 incorpora el panel profesional separado, todavía sin publicar.
Los permisos administrativos y las relaciones entrenador-cliente conservan
contratos distintos. [Despliegue y límites](ADMIN_HOSTING_2026_10_19.md).
WEB-006 publica desde GitHub Actions con cuenta FTPS confinada al admin,
recursos por versión y activación del índice después de transferirlos.
Conexión autorizada y primera ejecución completa comprobadas por HTTPS y Chrome;
[configuración y estado](ADMIN_DEPLOYMENT_2026_10_19.md).
UI-058 añade revisión editorial por identidad y un lector ADMIN de plantillas
compartido entre sesión y programa, sin importar pantallas del deportista.
La lectura de detalles es diferida y se conserva por ID hasta actualizar;
la confirmación relee contenido y referencias conservando las RPC existentes.
[Contrato y límites de concurrencia](ADMIN_PUBLICATION_REVIEW_2026_10_19.md).


**Reutilización acordada · TRN-003 · aclaración del 19/10/2026:** Javier confirma
que el espacio profesional debe aprovechar las herramientas existentes y evitar
dos copias de ADMIN. Modelos, validaciones y herramientas de creación comunes
deben mantenerse compartidos; navegación, clientes, guardado y autorización
conservan el contexto de cada aplicación. No se condiciona el portal a terminar
todas las funciones administrativas futuras.

La inspección del 19/10 encuentra modelos en `workout_core`, campos de autoría
en `workout_editor_ui` y diseño en `entrena_ui`. Los creadores completos de
sesiones/programas, portadas y recuperación de programas aún dependen de tipos,
rutas o repositorios administrativos. Se recomienda separar esos límites de
forma incremental, verificando primero su uso en ADMIN, y utilizar los paquetes
existentes cuando corresponda. `trainer_app/` sigue siendo el nombre propuesto
para una aplicación profesional independiente dentro del repositorio. La
distribución concreta y el primer recorrido están propuestos en
[Espacio de entrenadores](TRAINER_APP.md); esta revisión documental no inicia
una refactorización ni implementa permisos profesionales.

**Primer tramo implementado · TRN-007 · 20/10/2026:** `WorkoutEditorPage` vive
en `workout_editor_ui` y reúne el creador completo de sesiones y calentamientos
antes contenido en ADMIN. Recibe catálogo neutral, guardado e ID confirmado,
textos y campos adicionales; no depende de tipos administrativos ni del router.
`AdminWorkoutEditorPage` conserva el catálogo autorizado, las operaciones
existentes, `show_in_library` y el retorno por go_router. El paquete depende del
`entrena_ui` existente para la protección de salida, sin dependencias externas
nuevas. El creador de programas y el editor personal mantienen sus contenedores;
en ese primer tramo aún no existían permisos ni asignaciones profesionales; TRN-008/010 amplían acceso y clientes.

**Base de vínculo · TRN-008 · 20/10/2026:** `trainer_access`, su auditoría,
`trainer_invitations` y `trainer_client_relations` separan derecho profesional,
invitación y relación. Un índice único parcial impide más de un preparador
activo por alumno. Las RPC expuestas son invoker y delegan en funciones del
esquema no expuesto `trainer_private`, con comprobaciones de identidad y
capacidad. Las tablas no admiten escritura del cliente. El gestor de cuentas
administra el acceso comercial, sin lectura de relaciones privadas por ese
permiso. No se cambia Pro ni su creación personal. Configuración manual
deshabilitada, sin cuentas habilitadas; TRN-010 añade panel de acceso/clientes y las asignaciones siguen pendientes.
[Contrato y alcance de verificación en Dev](TRAINER_ACCESS_2026_10_20.md).

`website/next/` contiene un borrador local de la futura web de presentación.
Resume el recorrido que existe en desarrollo, anuncia iPhone y Android sin
ofrecer descargas y reserva entradas visibles pero desactivadas para
administración y entrenadores. No reemplaza `website/dist/` ni está desplegado.
Antes de habilitar esos accesos habrá que publicar cada panel y verificar sus
permisos y rutas reales.

## Desarrollo iOS en macOS · IOS-001 · 08/10/2026

La configuración nativa está adaptada a Flutter 3.47.5/Dart 3.13.4: mínimo
iOS 15, ciclo de vida `UIScene` y plugins mediante Swift Package Manager.
El registro de plugins ocurre al inicializar el motor implícito. Se conservan
`FlutterDeepLinkingEnabled=false` y el esquema `es.entrenaop` para Supabase.
Compilación y arranque comprobados en iPhone 17 Pro con iOS 26.3.1, usando solo
Supabase de desarrollo; análisis limpio y 591 pruebas correctas (una exclusiva
web omitida). No acredita aún un recorrido autenticado ni correo real en iOS.
Herramientas, comandos y límites en [IOS_DEVELOPMENT.md](IOS_DEVELOPMENT.md).

## Estado observado

Instantánea contrastada en código, análisis, pruebas y Supabase de desarrollo
el 6 de octubre de 2026. Alcance y limitaciones en
[AUDIT_2026_10_06.md](AUDIT_2026_10_06.md); no acredita producción ni recorridos
autenticados en dispositivos:

- Aplicación Flutter del deportista con destinos Android, iOS, web y Windows, y
  aplicación Flutter web independiente en `admin_app/` para autoría oficial.
- Toolchain instalado y verificado: Flutter 3.47.5 y Dart 3.13.4; Dart
  `>=3.13.0 <4.0.0`, coherente en ambas aplicaciones y paquetes compartidos.
- Dependencias declaradas para Bloc/Cubit, Equatable, `go_router`, GetIt,
  Supabase, vídeo, preferencias y utilidades.
- Estructura por funcionalidades para autenticación, panel de inicio,
  ejercicios, biblioteca, herramientas de carrera, evaluación física y por
  programa, preparaciones, perfil, contexto, agenda y entrenamientos.
  Se usan capas `domain`, `data` y `presentation` cuando existe
  una frontera que las justifica.
- Autenticación, router y contenedor de dependencias presentes.
- El árbol local contiene 131 migraciones SQL ordenadas: línea base y
  saneamiento, evaluación y preferencias, múltiples preparaciones, plantillas y
  ejecuciones, resultados y correcciones, idempotencia offline, creador
  personal versionado, agenda, formatos avanzados de fuerza, Carrera V1,
  autoría administrativa, evaluación periódica FAS 2027 y configurable,
  carrera 2 km v5, rendimiento v3, coordinación, ciclo adaptativo,
  contexto compartido y portadas editoriales. El historial de desarrollo
  coincide; 81 migraciones aún no estaban en Git al comenzar la auditoría.
- `packages/workout_core/` comparte contratos y validación de sesiones y
  ejercicios entre ambas aplicaciones; `packages/workout_editor_ui/` comparte
  sus formularios y controles de edición sin mezclar navegación, persistencia
  ni permisos.
- `packages/entrena_ui/` concentra tema, tokens semánticos, tarjetas de marca
  y wordmark de ambas aplicaciones. Solo depende de Flutter y no contiene
  navegación, persistencia, permisos ni reglas de negocio. La densidad y la
  composición de cada pantalla siguen perteneciendo a su aplicación.
- La navegación autenticada dispone de un contenedor persistente con las áreas
  Inicio, Mi plan, Biblioteca, Evolución y Perfil. En móvil utiliza una barra
  inferior, con Biblioteca en el centro; en pantallas amplias, navegación lateral.
  Biblioteca agrupa contenido público de EntrenaOP y contenido personal; Mi plan
  conserva planificación y prescripción. Los editores y repositorios existentes
  se reutilizan. La consulta nueva de ejercicios usa un Cubit y el caso de uso
  de lectura actual, sin acceder a Supabase desde las pantallas. Las URLs antiguas
  de sesiones se conservan dentro de la rama de Biblioteca (UI-003).
- La URL y la clave pública de Supabase se inyectan por entorno. El desarrollo
  apunta a un proyecto aislado y no modifica producción.
- El catálogo remoto original de Supabase fue auditado y su línea base quedó
  reconstruida. Las migraciones del repositorio son la fuente reproducible del
  esquema; esta revisión local no acredita por sí sola qué revisiones están
  desplegadas en producción.
- La línea base heredada contenía cinco tablas de producto; desarrollo tiene
  ahora 51 tablas públicas, todas con RLS. El campo heredado
  `profiles.role` permanece temporalmente por compatibilidad, pero la migración
  crea `admin_permissions` como autoridad administrativa independiente y
  retira al cliente la capacidad de modificar `role`.

Esta sección es una instantánea, no sustituye una auditoría completa.

Los recorridos manuales de fuerza V1 y Carrera V1 mínima están implementados de
extremo a extremo: biblioteca y sesiones privadas, creadores especializados,
agenda, vista previa, ejecución guiada, cola de mutaciones, historial y
corrección auditada. El
recorrido adaptativo 2 km ya genera prescripciones en desarrollo a partir de
marca, contexto, disponibilidad y resultados. La coordinación con rendimiento
y la continuidad automática están implementadas; el bloque deportivo mantiene
los límites descritos en `PROGRAMA_ADAPTATIVO.md`.

## Clean Architecture aplicada a EntrenaOP

**Directorio profesional · TRN-040 · reafirmado el 30/10/2026:** Javier exige
Clean Architecture también para el futuro directorio. El módulo separará
dominio, datos y presentación, con dependencias hacia contratos/reglas del
dominio. Elegibilidad, publicación, visibilidad, favoritos y denuncias no se
resolverán dentro de widgets ni dependerán del SDK de persistencia. Los
adaptadores concretos y la interfaz se conectarán mediante contratos e inyección
según los patrones existentes; el servidor seguirá siendo la autoridad para
permisos y derechos comerciales. Se reutilizará el dominio entre consumidores
cuando corresponda, sin importar una aplicación desde otra ni duplicar reglas.
No exige una clase/caso de uso por cada llamada ni crear paquetes preventivos.
El 30/10 Javier autoriza la primera entrega Dev. `trainer_access/directory`
separa dominio, datos y presentación compartida; app, Trainer y ADMIN inyectan
los adaptadores por cuenta. El servidor comprueba elegibilidad y visibilidad,
incluida la descarga de fotos privadas. La publicación queda deshabilitada hasta
concretar catálogo y textos; no se habilita ninguna cuenta del piloto.
[Alcance del directorio](TRAINER_PLATFORM.md#directorio-profesional-futuro--trn-040--28102026).

PRG-001 incorpora un catálogo editorial separado de preparaciones con baremos.
Autoría usa contratos puros y codecs compartidos, versiones de contenido y
enlaces con claves foráneas a sesiones/calentamientos. ADMIN escribe mediante
RPC administrativas; seguimiento y ejecuciones preparadas tienen propiedad
comprobada en servidor. La lectura usa RLS. Biblioteca y sus Cubit reutilizan
la vista previa y el ejecutor, con ajustes opcionales y retorno verificable.
Inicio recibe el repositorio de programas por inyección y muestra un resumen
acotado de seguimientos propios activos; la selección y el límite se aplican
en datos usando las RLS existentes. Abrir una ficha no inicia una ejecución.
PRG-005 distingue `abandoned_at` de `completed_at` mediante restricción e índice
parcial. El repositorio expone abandono por identificador de seguimiento; la RPC
verifica propietario y serializa con el inicio guiado, sin cerrar ejecuciones
automáticamente. Inicio y Programas iniciados filtran seguimientos activos en
servidor. Reiniciar selecciona un seguimiento nuevo sin alterar el historial.
PRG-007 añade categorías editoriales relacionadas por versión, fuera del JSON
de prescripción. El repositorio administrativo guarda documento y asignaciones
en una transacción; el catálogo de categorías usa identificadores, clave de
búsqueda única y revisión de edición. Las RPC conservan los argumentos antiguos,
validan administración y no conceden escritura directa al cliente. Las lecturas
de clasificación y portadas se agrupan por página. La búsqueda normaliza ambos
lados e incluye todas las categorías antes de paginar; no filtra solo la página
descargada. El ancho es responsabilidad de cada contenedor y la tarjeta mantiene
una única composición compartida.
No modifica motores ni lógica de ejecución. Contrato y comprobaciones en
[`PROGRAMAS_GUIADOS.md`](PROGRAMAS_GUIADOS.md).

Javier reafirma el 03/10/2026 que este es el criterio permanente del proyecto.
Los contratos deportivos compartidos conservan entidades y validaciones puras;
sus codecs JSON y adaptadores de Supabase pertenecen a la capa de datos.

Clean Architecture se utilizará para proteger las reglas del producto y hacer
posible su evolución, no como una plantilla que obligue a crear el mismo número
de archivos para cualquier operación.

Los criterios son:

- Organización principal por funcionalidad, con alta cohesión dentro de cada
  módulo.
- El dominio de entrenamiento, baremos y progresión no dependerá de Flutter,
  Supabase ni detalles de interfaz.
- Las dependencias apuntarán hacia las reglas de negocio. La presentación y la
  persistencia adaptarán sus datos al dominio, no al revés.
- Se introducirán contratos en fronteras reales: base de datos, almacenamiento,
  compras, salud, notificaciones o servicios externos.
- Un caso de uso tendrá sentido cuando exprese una acción u orquestación del
  producto; no se añadirá una clase que solo reenvíe una llamada por cumplir una
  estructura.
- Los estados de Bloc/Cubit representarán estados relevantes de la experiencia,
  incluyendo carga, éxito, vacío, error y recuperación cuando corresponda.
- Las reglas críticas se probarán sin widgets ni red. Las integraciones se
  cubrirán con pruebas en sus fronteras.

**Auditoría de dependencias · 20/12/2026:** se confirma la vigencia de ARCH-001
en el punto de guardado del 06/10 (`236f8b70`) y el trabajo posterior. Se
separan los contratos de los adaptadores en las tres aplicaciones, se retiran
las conexiones directas a Supabase de las pantallas detectadas y se traducen
los rechazos de persistencia en sus fronteras. Los contratos de edición
compartidos que necesitaban ser puros se trasladan a `workout_core`. La prueba
de arquitectura comprueba tanto dependencias directas como transitivas de
dominio y la independencia entre aplicaciones. Se mantienen los contratos
de servidor, las reglas deportivas, comerciales y los puntos de importación
compatibles. [Auditoría y límites](audits/CLEAN_ARCHITECTURE_2026_12_20.md).

La escalabilidad buscada consiste en poder añadir oposiciones, formatos de
sesión, entrenadores, derechos comerciales y organizaciones sin reescribir el
núcleo ni reinterpretar el historial. No consiste en construir hoy módulos que
todavía no tienen un caso de uso definido.

## Organización objetivo

La organización modular por funcionalidades es el punto de partida:

```text
lib/
  core/
    di/
    errors/
    navigation/
    router/
    theme/
    utils/
  features/
    auth/
    dashboard/
    exercises/
    physical_assessment/
    preparation_goal/
    profile/
    training_plan/
    workout_schedule/
    workouts/
```

Los nombres y módulos futuros no se crearán hasta que su caso de uso lo exija.
La dependencia general debe orientarse hacia el dominio, sin impedir soluciones
más sencillas cuando una abstracción no aporte valor.

## Modelo de entrenamiento

No se modela cada formato con columnas aisladas en una única tabla rígida. La
jerarquía actual separa plantilla, bloques, posiciones y series, y mantiene la
ejecución y sus resultados aparte. La planificación adaptativa deberá producir
esta misma estructura sin reinterpretar el historial existente.

La primera parte comprobable de esa jerarquía ya se modela mediante
`workout_templates → workout_blocks → workout_items → workout_sets`. Una serie
puede prescribir repeticiones, duración o distancia, además de carga, RPE/RIR y
descanso. Las tablas heredadas `routines`, `routine_exercises` y `session_logs`
se conservan temporalmente, pero no son el núcleo del nuevo recorrido.

Cada `workout_item` representa una posición ordenada dentro del bloque, no la
identidad única de un ejercicio. Dos posiciones pueden referenciar el mismo
ejercicio y mantener objetivos distintos; esto permite repetir una carrera u
otro movimiento en diferentes estaciones de un circuito, EMOM o AMRAP.

Al comenzar una sesión, `workout_executions` y `workout_execution_sets` copian
la identidad y la prescripción vigente de cada serie. El cliente registra los
resultados mediante funciones autenticadas y no puede insertar ejecuciones
arbitrarias. Esta copia constituye el primer límite histórico entre una
plantilla editable y el entrenamiento que realmente se realizó.

UI-016 añade `session_type` y `session_type_policy` a esa instantánea. El trigger
de inserción clasifica los bloques de la plantilla según `block_format_v1`:
`running`, `strength` o `mixed`, excluyendo calentamiento y vuelta a la calma
como trabajo adicional. La familia sin carrera se presenta como fuerza y
acondicionamiento. Ambos campos quedan inmutables mediante trigger y `CHECK`;
no amplía permisos de escritura. Las ejecuciones anteriores conservan `NULL`,
incluidas las que estaban en curso, sin backfill ni inferencia al leer o reanudar.
El detalle y sus pruebas se registran en `HISTORY_SESSION_TYPE_2026_10_08.md`.

La copia de ejecución incluye también la descripción y la URL de vídeo del
ejercicio. La sesión activa muestra siempre la explicación y carga el vídeo
solo cuando el usuario lo solicita, evitando consumo innecesario de datos.

VID-003 añade `exercise_video_assets` y la función Edge `exercise-video` para
Bunny Stream. Catálogo e instantáneas conservan referencias estables; el servidor
verifica identidad/permisos y genera firmas temporales al reproducir. Solo el
servidor cambia los estados; ADMIN publica tras comprobar el MP4 preparado.
La app reutiliza clips en una caché móvil de hasta 100 MiB, separada por proyecto,
cuenta y activo; web conserva la gestión del navegador. Migración y función en
Dev, con biblioteca/secretos conectados y subida, publicación y reproducción web
real comprobadas con un clip de 3.008 s. La consulta del deportista limita la
lectura a ejercicios públicos y propios antes de resolver fotos, incluso con
cuenta administradora; evita pedir imágenes privadas ajenas. RLS se conserva.
Pendientes móvil físico, límites fraccionarios y consumo. Contratos deportivos
sin cambios y espacio de entrenadores sin implementar. [Vídeos](VIDEOS.md).

Cada serie conserva por separado objetivo y resultado real (repeticiones,
tiempo, distancia, carga y esfuerzo aplicables). Una omisión usa el estado
`skipped`, por lo que nunca se contabiliza como una serie completada. PostgreSQL
comprueba que el resultado incluya la métrica principal prescrita y que solo el
propietario pueda resolver una serie pendiente de su sesión activa.

Carrera exige distancia y tiempo reales por tramo para derivar el ritmo, y la
medida real de la recuperación que se hubiera prescrito. El RPE se guarda al
cerrar la sesión; FC media y máxima son opcionales. Tanto sesión como parciales
conservan `result_source` (`manual` o `device`) para que una futura importación
no mezcle datos medidos con declaraciones manuales. El cumplimiento se deriva
de todos los parciales: tolerancia del 1 % en distancia, 2 % en duración y 5 %
en recuperación, además del rango de ritmo; nunca se decide por el promedio.

AMRAP constituye una excepción deliberada al resultado por serie: el bloque
tiene un límite temporal global y persiste un agregado inmutable con vueltas
completas, ejercicio parcial y repeticiones parciales. La ejecución conserva
también una instantánea del límite para que cambios posteriores en la plantilla
no reinterpreten el historial.

UI-046 añade un contador manual opcional por bloque, separado del resultado:
`WorkoutAmrapDraft` contiene campos de revisión y valida su conversión al
agregado; `WorkoutAmrapDraftStore` abstrae la persistencia local por cuenta y
ejecución. El codec y el adaptador de preferencias viven en datos y el Cubit
orquesta los incrementos, recuperación y envío. La secuencia, contador/reloj y
panel de revisión son widgets sustituibles sin acceso directo a almacenamiento
ni Supabase. Las marcas por ejercicio no forman parte del flujo.

El ejercicio parcial señala dónde termina la vuelta adicional; todos los
anteriores se consideran completos. La migración del 16/10 admite cero en ese
ejercicio para representar una parada justo entre movimientos; cero en el
primero se normaliza como ausencia de vuelta adicional. Las migraciones
`20261016090723` y `20261016090736` se aplican y verifican el 16/10/2026 en
Supabase de desarrollo, con prueba transaccional y ROLLBACK.
El contrato remoto serializa por ejecución, reconoce un resultado idéntico
reintentado y rechaza un agregado diferente. Una escritura aceptada/encolada
avanza la proyección sin depender de releer; los fallos posteriores de limpieza
se muestran como advertencias y no como rechazo del guardado. Un rechazo
PostgREST se traduce en datos a `WorkoutAmrapSaveFailure`; la presentación no
depende de tipos de Supabase. El agregado confirmado conserva su inmutabilidad.

Al resolver AMRAP se declaran manuales también las filas de ejecución que pasan
a completadas (`result_source='manual'`), sin rellenar marcas individuales.
La migración `20261016090736` corrige esa omisión, que infringía la restricción
general de fuente introducida por carrera (`23514`). Las pruebas SQL del flujo
deben ejecutarse con esa restricción y el contrato de rendimiento presentes;
un esquema del núcleo anterior no acredita la integración vigente.

UI-047 limita la nueva selección de RPE real a enteros en presentación; los
modelos y el almacenamiento conservan precisión decimal para no reescribir el
historial o los borradores. Reutiliza el selector de esfuerzo en registro común,
resultado deportivo y corrección; no modifica RIR, prescripciones ni algoritmos.
El cierre de ejecución aceptado/encolado se proyecta sin una segunda lectura
obligatoria. Las tareas de limpieza y contador no transforman una aceptación en
rechazo. Antes de crear o retomar una ejecución, el repositorio sincroniza las
mutaciones pendientes y comprueba la identidad para que un cierre en cola no se
recupere como una sesión activa. La pantalla no accede a preferencias ni RPC.

UI-048 amplía la selección entera a RIR y mueve el mismo control a
workout_editor_ui; la ruta anterior lo reexporta para mantener sus consumidores.
La regla pura supportsRirForTask vive en workout_core y depende de medición,
intención y modo de esfuerzo, no del temporizador. El serializador compartido
publica únicamente el RIR aplicable, sin alterar el DTO guardado localmente.
El ejecutor conserva borradores decimales heredados pero no envía RIR nuevo
incompatible; la confirmación de borradores también valida esa aplicabilidad,
sin borrar el contenido heredado. La corrección histórica conserva el dato anterior
al editar otros campos. Las validaciones tipadas coinciden con el contrato del servidor, sin
cambiar tablas, RPC de adaptación ni umbrales.

Una serie completada puede corregirse durante las 24 horas siguientes, con un
máximo de tres cambios. La operación exige un motivo y conserva en una tabla de
auditoría los valores anteriores y posteriores; Flutter no dispone de permisos
para modificar directamente el resultado ni su registro de correcciones.

UI-040 añade un borrador de registro durante una ejecución abierta sin modificar
ese contrato SQL. `WorkoutSessionSetDraft` vive en dominio y valida que se pueda
confirmar la métrica, sin dependencias de Flutter, JSON ni preferencias.
`WorkoutSessionDraftStore` es el puerto de persistencia; su implementación y el
modelo JSON viven en datos. Las claves locales incluyen cuenta y ejecución,
fijadas al crear el ejecutor; las escrituras se serializan y un contenido
ilegible no se sobrescribe como vacío. GetIt conecta estas piezas.

`ActiveWorkoutCubit` coordina los casos de uso y la recuperación de borradores.
`workout_execution_rest_policy.dart` calcula la recuperación según el formato;
la vista solo proporciona el tiempo medido, también en EMOM.
Una serie terminada sin confirmar es una proyección local para permitir el
avance y el descanso; no se envía como resultado al servidor ni al algoritmo.
Confirmarla utiliza `CompleteWorkoutSetUseCase`, con la idempotencia y cola
vigentes. Los ajustes posteriores se conservan localmente y se consolidan una
vez al cerrar mediante `CorrectWorkoutSetUseCase`; no se elude su auditoría,
conexión o límites. El cierre exige revisar los datos pendientes. Las vistas y
componentes sustituibles solo presentan estados y acciones. La ficha de técnica
es compartida con biblioteca, con edición opcional según el contexto. Detalle
visual y límites de recuperación en `docs/VISUAL_DESIGN.md`, UI-040.

Salir de la pantalla mantiene la ejecución en curso y permite recuperarla. El
abandono es una transición terminal distinta que conserva las series resueltas,
deja las pendientes sin falsearlas como omitidas y registra un motivo
estructurado. Esta diferencia será una entrada auditable para la adaptación.
UI-019 corrige la visibilidad del abandono: depende de la ejecución en curso,
no de que queden series pendientes, y sigue disponible esperando el cierre final.
UI-022 añade Salir sin guardar como descarte explícito de la ejecución en curso,
incluidas sus series registradas, mediante una RPC distinta del abandono.
UI-020 ofrece desde la flecha seguir, retomar o abandonar con la misma operación
y motivo que el botón inferior. `WorkflowDraftGuard.confirmExit` es opcional y
se ejecuta después de los controles existentes de guardado/borrador; los demás
formularios conservan su confirmación predeterminada. Un fallo de abandono no
autoriza al router a salir. Los tiempos escritos por el reloj o por el objetivo
se convierten de segundos a min:seg; el resultado mantiene segundos reales,
sin aplicar a esos valores el formateador de dígitos destinado al teclado.
Estado, alcance y regresiones de salidas en
[SESSION_CONTROLS_2026_10_08.md](SESSION_CONTROLS_2026_10_08.md).

Modificar una plantilla no debe cambiar sesiones ya realizadas ni el baremo con
el que se evaluaron.

## Identidad, acceso y negocio

### Recuperación y confirmación · UI-013 · 08/10/2026

`AuthSessionChange` diferencia perfil autenticado y sesión de recuperación.
El datasource conserva `AuthChangeEvent.passwordRecovery` del SDK; el Cubit lo
presenta y `go_router` mantiene la ruta de contraseña hasta terminar/cancelar.
El arranque escucha `initialSession` en un único flujo, sin una consulta paralela
que pudiera restaurar el perfil y saltarse el recorrido. Lecturas/respuestas
anteriores se descartan al cambiar o cerrar la identidad; renovar la misma
recuperación no reemplaza guardado ni confirmación.

Solicitud, reenvío y actualización usan Supabase Auth/PKCE; el servidor autoriza
el cambio. El nuevo marcador de preferencias guarda propietario y éxito visible,
solo para restaurar la interfaz con la sesión actual del SDK. No almacena la
nueva contraseña ni tokens del enlace; no modifica la persistencia de sesión
del SDK. La guarda de página no representa una restricción de permisos de
Supabase. Terminar/cancelar usa `SignOutScope.local`.

`AuthRedirect` resuelve el retorno por entorno: origen/path web sin parámetros,
callback móvil `es.entrenaop://auth-callback/` y override `AUTH_REDIRECT_URL`.
HTTP local se permite únicamente en desarrollo; se rechazan credenciales,
consulta o fragmento en el destino. Android/iOS entregan el callback al SDK,
con la interpretación automática de Flutter desactivada. La configuración
parcial en `tools/account_access_dev/supabase/config.toml` declara únicamente
retornos de desarrollo y conserva las demás propiedades remotas. No se cambia
RLS, rol, derechos comerciales ni producción. Pruebas del SDK con HTTP simulado
y configuración remota comprobada. Compilación y arranque iOS comprobados en
IOS-001; el recorrido de correo real en iOS y dispositivo físico sigue pendiente.
MAIL-002 añade la plantilla española de confirmación en Dev, conservando
`ConfirmationURL` y PKCE. Confirmar el correo en servidor puede completarse
antes de que falle el canje de sesión en otro perfil de navegador. El aviso de
enlace rechazado ofrece acceso, recuperación y reenvío de confirmación; este
último muestra una respuesta condicional y no acredita entrega. No se añade
una consulta pública del estado de confirmación ni se cambia la autenticación.
Alcance y límites en
[REFRESH_ACCOUNT_2026_10_08.md](REFRESH_ACCOUNT_2026_10_08.md).

### Separación de responsabilidades

- Supabase Auth representa la identidad.
- El perfil contiene datos personales de la aplicación.
- Los permisos administrativos se modelan por separado.
- La suscripción y sus derechos se derivan de una fuente fiable y no pueden ser
  autoasignados desde Flutter.
- El seguimiento se representa como servicio/relación entre entrenador y
  cliente, con ciclo de vida propio.
- RLS debe autorizar cada operación según el recurso; el acceso no se reduce a
  “cada usuario solo ve sus filas”.
- Las operaciones sensibles pueden requerir funciones o backend de confianza.
- Un usuario podrá actuar como deportista y entrenador al mismo tiempo.
- La futura pertenencia a una academia se representará como membresía de una
  organización, no como un nuevo valor excluyente de `role`.
- Los derechos comerciales tendrán vigencia y fuente verificable; no se
  inferirán de la interfaz que esté viendo el usuario.

Conceptualmente se mantendrán separados:

```text
identidad
├── perfil personal
├── permisos administrativos
├── derechos comerciales
├── relaciones entrenador-cliente
└── membresías de organización (futuro)
```

## Datos y algoritmo

- Flutter valida entrada y ofrece feedback temprano.
- PostgreSQL conserva la integridad mediante constraints, relaciones y tipos.
- `training_preferences` guarda disponibilidad, duración, continuidad y
  material. La señal de revisión profesional bloquea una futura planificación
  automática sin almacenar diagnósticos ni texto médico.
- `preparation_programs` identifica recorridos estables, tanto de acceso como
  de evaluación interna. Sus baremos viven en catálogos versionados separados.
  `preparation_goals` guarda las preparaciones que sigue cada usuario y sus
  fechas objetivo. Puede mantener varias activas, pero no duplicar el mismo
  programa mientras permanezca activo.
- `program_assessment_tests` guarda las definiciones que el administrador crea
  para programas borrador: nombre, unidad, dirección favorable, protocolo,
  orden y columna H/M aplicable. `program_assessment_scoring_rules` conserva
  fuente, versión y regla global; `program_assessment_score_bands` guarda los
  tramos de marca y puntos por columna. Las RPC limitan la autoría al admin y
  evitan intervalos solapados. La simulación calcula puntos y aprobado sin
  persistir marcas. El borrador CNP 2026 contiene el anexo II del BOE como
  primer ejemplo completo, todavía no publicado ni conectado a la captura del
  deportista. Los catálogos oficiales existentes de Tropa y FAS permanecen
  independientes.
- El programa `fas_periodic_assessment` está habilitado en desarrollo con
  registro repetible e historial propios. La migración
  `20260923006000_fas_periodic_assessments.sql` conserva versión, fecha, edad,
  categoría y marcas por prueba. Cada test pertenece al usuario; la preparación
  es contexto opcional y su propiedad se valida mediante RPC cuando se aporta.
  RLS limita la lectura al propietario. Los mínimos de 20 puntos del anexo II
  de DEF/15/2026 viven en PostgreSQL. El cliente contiene además el catálogo
  íntegro y versionado de 0–100 puntos y un calculador de dominio puro. La
  simulación no persiste nada, pero el usuario puede guardar explícitamente el
  test fechado en su historial personal sin crear una preparación. Ninguno
  equivale a aptitud oficial y la norma no define una puntuación total. Tropa
  conserva su catálogo e historial, sin reutilización de sus marcas.
  Una RPC permite asociar expresamente un test personal de los últimos 30 días
  a una preparación activa del mismo usuario y del programa FAS. Conserva las
  marcas y la fecha y rechaza test ajenos, antiguos o ya asociados. Este límite
  es provisional y específico de la asociación FAS.
  La fecha de nacimiento del perfil alimenta la edad calculada para cada
  intento; un trigger de PostgreSQL rechaza edades que no coincidan con esa
  fecha. El usuario puede corregir el perfil, sin alterar las marcas
  históricas. La categoría del baremo sigue declarada por el usuario.
- Las preparaciones, la planificación y las sesiones personales son conceptos
  distintos. `scheduled_workouts` actúa como agenda global del usuario y puede
  reunir distintas fuentes; una futura planificación adaptativa atenderá
  varios objetivos sin sumar de forma ingenua planes incompatibles.
- Fuerza/rendimiento usa reglas puras en PostgreSQL y adaptadores autenticados,
  junto a un repositorio de aplicación que no expone Supabase a presentación.
  `performance_v1_1` prescribe desde calibración y ejecuciones; el coordinador
  solicita a `running_2k_v5` propuestas restringidas por agenda, tiempo y regiones.
  Perfil/protocolo/montaje, dosis y resultados conservan versiones y evidencia.
  La publicación conjunta es transaccional e idempotente, usando plantillas,
  agenda, ejecutor, cola offline e historial existentes. RLS permite lectura
  propia y exige RPC para escribir. ADMIN vincula estrategias revisadas a pruebas
  de programas borrador; FAS/Tropa conservan adaptadores de sus catálogos.
  Hay 64 perfiles públicos: catálogo v1 de 63 variantes y ampliación v2 del
  circuito de 16 m. Los laboratorios Dart anteriores son experimentales, no
  otra autoridad de prescripción. Se reserva la agenda global, sin afirmar
  optimización simultánea de todos los programas. Detalle:
  `docs/MOTOR_FUERZA_RENDIMIENTO_V1.md`.
- STR-019 conserva instrucciones propias del elemento de sesión en
  `workout_execution_sets.item_instructions`: el servidor las copia al iniciar
  y rechaza su modificación. La presentación las mantiene al registrar resultados;
  los históricos anteriores quedan sin ese dato, sin reconstruirlo desde una
  plantilla editada. El calentamiento nuevo se construye en servidor desde los
  patrones del trabajo y se puede revisar antes de publicar. Las capacidades
  opcionales de prescripción `records_stimulus_responses` y
  `records_penalty_seconds` delimitan los campos del ejecutor; un recorrido
  fijo no recibe preguntas reactivas por compartir unidad de cronometraje.
  No se han activado el banco externo de estímulos ni una nueva dosis deportiva.
- Una marca física se guarda como hecho del usuario dentro de su contexto de
  evaluación. Al entrar en otro programa, una marca previa pertinente solo se
  puede sugerir si prueba, unidad, protocolo y vigencia son compatibles. El
  usuario ve fecha y procedencia y decide si la usa; no hay autocompletado
  silencioso ni traslado de una puntuación oficial entre baremos. Un test
  guardado en la calculadora FAS pertenece exclusivamente a Mejora FAS. La RPC
  de asociación comprueba el identificador del programa; ningún otro programa
  puede usar ese test aunque comparta pruebas o unidades.
- El entrenamiento distingue cuatro niveles: ejercicio, plantilla de sesión,
  prescripción privada y ejecución. Una plantilla pública puede servir como
  estructura, pero el algoritmo genera una nueva versión privada con origen
  `algorithm`; no modifica la plantilla ni una prescripción histórica.
- `workout_templates.origin` separa contenido de sistema, usuario, entrenador y
  algoritmo. La biblioteca de sesiones sueltas muestra plantillas públicas
  publicadas con `show_in_library` activado (PRG-009); la marca editorial no altera
  lectura por identidad ni ejecución desde programas guiados. Los resúmenes de
  Biblioteca incluyen nombres de ejercicios sin cargar sus series. Por su parte,
  las prescripciones adaptativas y las sesiones personales permanecen privadas.
- Las sesiones personales convencionales se crean mediante
  `create_personal_workout_template(jsonb)`. La función valida de nuevo el
  borrador y guarda plantilla, bloque, ejercicios y series en una única
  transacción; el cliente no encadena inserciones parciales.
- Los ejercicios propios se crean mediante `create_personal_exercise`. La
  función toma `auth.uid()` como propietario y fija en servidor `origin = user`
  e `is_public = false`; el cliente solo proporciona contenido descriptivo. El
  catálogo consulta contenido público y ejercicios propios, dejando que RLS
  descarte cualquier otro registro privado.
- Su edición usa `update_personal_exercise` (UI-012, 08/10/2026). La función
  valida `auth.uid()`, autoría, origen usuario y privacidad; reutiliza la
  normalización editorial y actualiza únicamente contenido descriptivo. La
  imagen se sube primero a una ruta nueva privada; la función comprueba ruta y
  objeto y guarda contenido e imagen juntos. `p_replace_image = false` conserva
  la foto; con `true` admite sustitución o retirada. Nunca recibe permisos,
  propietario ni URLs firmadas. No modifica plantillas, dosis ni instantáneas
  de ejecución. No ofrece borrado de ejercicios ni revisiones concurrentes;
  prevalece el último guardado. No se eliminan imágenes antiguas o de una
  operación incierta: la limpieza de objetos huérfanos queda aparte.
- `WorkoutEditorDraftStore` persiste localmente una instantánea completa del
  editor con espera corta entre cambios. La clave v2 incluye propietario y
  distingue `new`, `new-running` y cada plantilla existente. El adaptador se
  crea por editor y conserva su propietario durante guardados tardíos. Guardar
  la sesión elimina su borrador; un dato ilegible se conserva sin ofrecerlo al
  editor. Los borradores v1 sin propietario permanecen intactos para recuperación
  explícita: no se asignan a la primera cuenta que inicia sesión. No sincroniza borradores entre
  dispositivos ni escribe en Supabase en cada pulsación.
- El borrador personal contiene de uno a diez bloques. Pueden ser
  convencionales, superseries, circuitos, intervalos de trabajo, Tabata, EMOM o
  AMRAP. Los formatos gobernados por rondas exigen una serie por ejercicio y
  ronda; Supabase vuelve a validar esa simetría. Los intervalos de trabajo
  admiten un solo ejercicio y no modelan carrera. Tabata materializa ocho
  posiciones de 20 segundos y 10 de pausa, repitiendo la secuencia de
  movimientos elegida cuando sea necesario.
- EMOM representa una secuencia de estaciones de un minuto. Cada ejercicio
  ocupa un minuto y las vueltas repiten el orden completo; la duración del
  bloque es `vueltas × ejercicios` y queda limitada a sesenta minutos. Al
  resolver una estación, el cliente calcula el tiempo restante hasta el
  siguiente minuto en vez de añadir un descanso completo.
- `workout_execution_sets.block_format` conserva el formato ejecutado. El
  cliente ordena los bloques agrupados o temporizados por ronda y después por
  ejercicio. En circuitos, el descanso prescrito en cada estación representa
  la transición a la siguiente; el descanso del bloque se usa al terminar la
  ronda. Superseries conservan únicamente la pausa final de la ronda.
- La carrera no se fuerza dentro de los intervalos de fuerza-resistencia. El
  formato `running` usa un único ítem estable y una lista ordenada de series que
  actúan como tramos. Cada tramo tiene exactamente un objetivo por distancia o
  duración, un ritmo exacto o rango opcional y recuperación propia pasiva,
  andando o trotando. Ritmo y recuperación se copian a
  `workout_execution_sets`; el resultado real exige distancia y duración y
  permite derivar el ritmo sin almacenarlo como una segunda verdad.
- Repeticiones y pirámides son ayudas del creador. La RPC recibe y valida la
  lista expandida, y los `CHECK` más un trigger relacional impiden usar campos
  de carrera en bloques de fuerza. El ejercicio de sistema `Carrera` sirve como
  ancla de la jerarquía, no como sustituto de los intervalos existentes.
- Especializar fuerza y carrera no crea dos planificadores aislados. Ambos
  motores propondrán estímulos dentro de su dominio y un coordinador de carga
  trabajará sobre la semana completa: objetivos simultáneos, fatiga,
  disponibilidad, proximidad entre sesiones y pruebas de cada preparación. El
  resultado seguirá siendo una prescripción versionada en la agenda común y
  podrá ser de fuerza, carrera o combinada.
- Duplicar una sesión copia atómicamente toda su jerarquía. Retirarla de la
  biblioteca significa archivarla, no borrar resultados históricos.
- `workout_templates.family_id`, `version` y `previous_version_id` relacionan
  las revisiones. Editar una sesión personal crea una plantilla nueva y archiva
  la anterior; las ejecuciones conservan tanto su referencia como su snapshot.
- Una entrada de `scheduled_workouts` fija el identificador de plantilla y una
  instantánea visible de nombre, versión y duración. Las escrituras se realizan
  mediante RPC y su estado se sincroniza desde la ejecución; el cliente no
  puede adjudicarse sesiones de otro usuario.
- `scheduled_workouts.preparation_goal_id` conecta opcionalmente una sesión con
  una preparación activa. No sustituye a `source`: la primera propiedad expresa
  para qué objetivo se entrena y la segunda conserva quién originó la plantilla
  (`system`, usuario, algoritmo o entrenador). La RPC disponible al deportista
  programa exclusivamente sesiones libres con vínculo nulo; asignar el objetivo
  queda reservado a servicios de confianza. PostgreSQL también impide al
  deportista reprogramar o retirar una sesión oficial ya pautada.
- `GetPreparationDetailUseCase` compone la preparación, la última evaluación de
  Tropa expresamente vinculada, el control de 2 km propio y la agenda sin
  inventar una prescripción. La evaluación configurable y Mejora FAS tienen
  recorridos e historiales propios. El inicio comprueba el registro de cada
  preparación activa por separado; esa comprobación no valida la vigencia
  deportiva de las marcas.
- Al comenzar, la ejecución copia la prescripción efectiva por serie. El
  historial no cambia aunque después evolucione la plantilla o el algoritmo.
- Estas preferencias son entradas de contexto, no una prescripción. No generan
  una rutina hasta que las reglas deportivas estén validadas y versionadas.
- Los eventos o resultados históricos deben ser inmutables o estar versionados
  cuando su modificación altere decisiones pasadas.
- Cada recomendación relevante del algoritmo debe guardar versión, entradas,
  salida, razones y cualquier anulación manual.
- La primera versión será determinista antes de estudiar técnicas menos
  explicables.

### Autoría oficial y generación adaptativa

El futuro plan oficial separará dos responsabilidades que no deben confundirse:

1. **Autoría deportiva:** Javier define programas, fases, criterios de avance,
   límites y sesiones base. Ese contenido se publica en versiones inmutables.
   Al principio puede cargarse mediante migraciones o datos revisados en Git.
   `admin_app/` es una aplicación Flutter web independiente dentro del mismo
   repositorio. Crea programas y sesiones oficiales en borrador. El paquete
   Dart puro `packages/workout_core/` comparte modelo, validaciones,
   estimación de carrera, serialización y lectura de plantillas entre panel y
   app del opositor; no comparte navegación ni guardado personal. El paquete
   Flutter `packages/workout_editor_ui/` comparte campos de tramos de carrera,
   búsqueda de ejercicios, selector de formatos y campos de series de fuerza.
   TRN-007 añade el creador completo de sesiones/calentamientos consumido por
   ADMIN mediante un adaptador; el editor personal mantiene su contenedor.
   La publicación y la edición personal siguen siendo responsabilidades
   distintas. La función
   `create_admin_workout_draft` exige `admin_permissions`, crea la sesión
   privada y registra su destino en `program_workout_templates` en una
   transacción. El destino `general` permite publicación pública; PRG-009 separa
   mediante `show_in_library` la aparición en el listado de sesiones sueltas,
   conservando reutilización de esa versión en varios programas guiados;
   el destino `program` permanece privado aunque esté publicado, reservado para
   la futura prescripción de esa preparación. Ninguno crea agenda.
   La edición de borradores reemplaza la versión privada; revisar una sesión
   publicada crea otra versión en borrador y conserva el historial. La retirada
   de sesiones publicadas archiva, mientras que un borrador sin referencias
   puede borrarse físicamente.
   Una sesión con agenda pendiente o en curso no puede retirarse hasta resolver
   esas citas, pues su ejecución todavía necesita leer la plantilla.
   La app del deportista no importa código administrativo y no puede publicar
   ni asignar estas sesiones. Aún faltan fases y reglas.
2. **Prescripción individual:** un servicio de confianza ejecuta reglas
   deterministas y versionadas sobre preparación, marcas, disponibilidad e
   historial. Selecciona o materializa la sesión privada correspondiente, la
   registra con origen `algorithm` y la coloca en la agenda con sus entradas y
   razones auditables.

Flutter se limita a recoger contexto, mostrar la explicación, iniciar la sesión
y registrar el resultado real. No publica reglas, no asigna
`preparation_goal_id` y no decide progresiones. El panel administrativo tampoco
debe convertirse en una planificación manual diaria para todos los usuarios:
servirá para diseñar, validar, publicar y, en una fase profesional, anular una
decisión concreta dejando auditoría.

El panel básico de autoría ya existe. La vertical 2 km usa un solo planificador
de servidor, versionado y auditable, para FAS, Tropa y programas con un módulo
compatible. Materializa las sesiones en `workout_templates`,
`scheduled_workouts` y el ejecutor común; Flutter no decide la progresión.
Una declaración de series previas queda en el contexto y en la instantánea de
entrada, pero no sustituye ejecuciones verificadas. El reinicio transaccional
por preparación elimina decisiones y sesiones automáticas sin tocar marcas,
contexto ni sesiones personales; requiere cuenta propietaria y sesión no activa.
Fuerza/rendimiento v2 ya participa en el coordinador común. Las preparaciones
guardadas pueden pausarse/retomarse con un único generador; la prescripción
simultánea de varios programas sigue pendiente. Contrato vigente:
[PROGRAMA_ADAPTATIVO.md](PROGRAMA_ADAPTATIVO.md).

## Sesión activa y funcionamiento sin conexión

La sesión activa es una frontera de fiabilidad. Los temporizadores y las
mutaciones pendientes se persisten localmente para sobrevivir a un reinicio y
sincronizarse al recuperar la conexión. La misma base se usa ya en sesiones
convencionales, superseries, circuitos, intervalos, Tabata, EMOM y AMRAP.

El servidor seguirá siendo la autoridad para permisos, derechos comerciales,
asignaciones y datos consolidados. El soporte local no debe convertirse en una
forma de eludir reglas de negocio o seguridad.

Los temporizadores de series usan una instantánea local con fase, instante de
inicio y tiempo acumulado. Así pueden reconstruirse después de salir de la
pantalla o reiniciar la aplicación sin escribir continuamente en Supabase. La
instantánea se elimina al completar, omitir o abandonar la serie.

Completar u omitir una serie y finalizar o abandonar una sesión pasan por una
cola persistente. Cada mutación conserva un UUID estable y el servidor registra
un recibo dentro de la misma transacción que el cambio. Así, un reintento tras
una respuesta perdida no aplica dos veces la operación. Flutter muestra el
resultado de forma optimista y avisa mientras existan cambios pendientes. Las
validaciones y los permisos siguen ejecutándose en PostgreSQL; las correcciones
históricas permanecen deliberadamente en línea por ser una operación auditada.

El límite es deliberado: la cola no replica el catálogo ni la agenda y no
permite arrancar offline una sesión nunca cargada. Tampoco sincroniza entre
dispositivos los borradores del editor o las instantáneas de temporizador.

**Aislamiento local corregido el 06/10/2026:** cada mutación captura su
propietario al registrarse y se persiste en una cola v2 por cuenta. El adaptador
serializa lecturas/escrituras; un fallo offline que termina tras cambiar de
cuenta conserva la operación del propietario original. La sincronización se
detiene antes del siguiente envío si cambia la identidad y retira el recibo
únicamente de la cola original. Una lectura sin sesión no expone pendientes.
Los permisos y la idempotencia remotos permanecen en PostgreSQL.

La cola v1 se conserva íntegra. Su recuperación consulta mediante RLS el
propietario exacto de la ejecución (o de la ejecución de la serie); sin red o
sin correspondencia no se mezcla con la cola actual. Un marcador por cuenta
evita recuperar otra vez una operación ya enviada. Los datos ilegibles no se
sobrescriben con una cola vacía. Los borradores se separan también por cuenta;
los v1 carecen de prueba de propiedad y requieren recuperación explícita,
todavía sin interfaz de importación. Pruebas de cambio A/B, concurrencia,
migración y guardados tardíos en `workout_account_isolation_test.dart`.

Los avisos usan preferencias locales independientes. UI-018 sustituye
SystemSound.alert (ignorado en Android/iOS/web) por WAV originales empaquetados
y audioplayers 6.8.1. Un adaptador de audio reutiliza el reproductor, precarga,
evita acumulación y aísla fallos. HAPT-001 sustituye en Android los efectos de
teclado de HapticFeedback por pulsos finitos del motor mediante un canal nativo,
con permiso normal VIBRATE, ajustes de notificación/No molestar y cancelación al
salir de primer plano. HAPT-002 usa el mismo canal en iOS con Core Haptics y
pulsos continuos finitos, sin permiso de notificaciones ni paquetes nuevos.
El motor y su player se conservan durante la sesión, se recrea el player tras
interrupciones y se cancelan al perder primer plano; no se repiten avisos al
volver. Solo se generan eventos hápticos, separados del reproductor de audio.
Web conserva HapticFeedback de Flutter. Un dispositivo sin motor compatible
comunica indisponibilidad; no se simula éxito con un toque de interfaz.
El ejecutor emite hitos de preparación, inicio, mitad, diez segundos y final;
UI-019 añade un pitido breve a tres, dos y un segundo del final del trabajo,
reutilizando el WAV de preparación, sin reproducir segundos pasados al restaurar;
no cambia prescripción ni confirmación de resultados. El descanso restaurado
conserva duración original y tiempo ya transcurrido. El diálogo permite probar
sonido o vibración sin guardar preferencias; VIBRATE no exige diálogo. Samsung
cancela los avisos clasificados como notificación si la app tiene sus
notificaciones bloqueadas. La prueba manual solicita POST_NOTIFICATIONS en
Android 13+ y espera la decisión; los hitos del reloj no abren peticiones.
Un bloqueo conocido se comunica como fallo, con ayuda para los ajustes de la
app, y no impide el sonido ni la ejecución. Verificación
en pruebas, Chromium y APK debug. IOS-002 acredita compilación y reproducción
del banco iOS en simulador y escucha confirmada por Javier: la ejecución antigua
carecía del plugin y los WAV; actualizar/reconstruir fue suficiente, sin cambios
en el contexto de audio. Javier confirma después vibración física en Samsung
SM-A326B/Android 13 tras conceder el permiso de notificaciones. Percibe un pequeño
adelanto sobre el sonido, aceptable y sin medir; no se garantiza sincronización
física exacta. La primera sesión activa ofrece el permiso en Android 13+ si
falta y la vibración está activada; el usuario elige Permitir avisos o Ahora no.
Una marca local recuerda la oferta para no repetirla; la petición se conserva
también en la prueba manual. Una denegación o fallo permite continuar, sin
modificar preferencias ni resultados. El nuevo recorrido de entrada está
verificado en pruebas, pendiente de un Android físico sin permiso.
iPhone físico, auriculares y convivencia con otros
sonidos conservan sus verificaciones pendientes.
No garantiza ejecución en segundo plano. Contrato, recursos y límites en
[WORKOUT_AUDIO_2026_10_08.md](WORKOUT_AUDIO_2026_10_08.md).

## Navegación y presentación

`go_router` gestiona las rutas de la app del deportista y del admin. Los diálogos
conservan el mecanismo modal de Flutter.

UI-024 explicita las páginas del deportista mediante `materialAppRoute`:
`go_router` 18 detectaba el `MaterialApp` de `material_ui`, diferente del de
Flutter utilizado aquí, y elegía páginas sin transición. Se conservan claves,
argumentos de ruta/consulta, restauración y `onExit`; el contenido se obtiene
de los settings actuales para respetar la reutilización de páginas.
El tema de la app habilita Cupertino en Android, iOS y web, ofreciendo el mismo
gesto de borde independientemente de la navegación de tres botones del teléfono.
Android mantiene disponible atrás del sistema y sus confirmaciones.
Las rutas con `onExit` desactivan el gesto interactivo previo a la decisión;
su borde solicita `go_router.pop` y deja la pantalla inmóvil si se cancela o
falla el borrador. `PopScope` conserva su contrato y el mismo acceso protegido
al gesto. El adaptador pertenece a la app del deportista, no al paquete visual
compartido ni al admin. No cambia la jerarquía de navegadores o las pestañas.

El área autenticada del deportista usa
`StatefulShellRoute.indexedStack` para conservar el estado independiente de
Inicio, Mi plan, Biblioteca, Evolución y Perfil. `AppShell` representa esos destinos como
`NavigationBar` en móvil y `NavigationRail` en pantallas amplias. La evaluación
inicial queda fuera del contenedor porque es un flujo concentrado y temporal.

Evolución separa actividad, evaluaciones/controles e historial de entrenamientos.
UI-011 añade `/assessment/history/preparations/:goalId`: el router compone
`PreparationMarksData` mediante repositorios existentes de Tropa, FAS,
evaluación configurable y controles de carrera. La página consulta hechos
guardados; el botón de registro abre las tareas existentes en el navegador raíz
y reconsulta al retornar. Los widgets no consultan Supabase ni activan programas.

`WorkoutHistoryQuery`, en dominio, expresa preparación, tipo histórico,
fechas civiles, estado, límite y cursor. El caso de uso y repositorio transmiten esos criterios al
datasource; este conserva propietario y exclusión de ejecuciones en curso.
El orden descendente `(started_at, id)` y el cursor evitan desplazamientos por
inserciones recientes y ordenan empates. Se solicita una fila adicional para
detectar otra página. Refrescar reconsulta páginas pequeñas hasta la profundidad
ya abierta; no depende de aumentar un único límite de respuesta del servidor.
La fecha final incluye el día civil completo, convirtiendo sus límites a UTC.

El filtro de preparación usa el vínculo existente
`scheduled_workouts.execution_id` y `preparation_goal_id`, mediante una relación
PostgREST interna. No añade campos a la ejecución ni consulta su plantilla
vigente para reinterpretar datos históricos. La lista ofrece preparaciones
no archivadas; el historial general conserva también ejecuciones sin vínculo.
UI-016 filtra el tipo copiado en la ejecución antes de ordenar/paginar;
`unclassified` representa `session_type is null`, sin consultar la plantilla.
La política de clasificación se conserva en el modelo al actualizar resultados.

Las páginas y controladores de resultados se identifican por cuenta y recurso.
Renovar la misma cuenta conserva estado; sustituirla descarta la consulta local.
Raíz, historial físico y detalle de ejecución ignoran consultas antiguas y no
emiten después de cerrarse. El historial FAS conserva resultados y expansión
al fallar el refresco. Sus puntos reutilizan el catálogo local de la versión
almacenada; otra versión permite ver marcas, pero no calcular puntos con un
baremo distinto. Los resultados configurables muestran puntuación e intentos
del snapshot. UI-011 no incorporaba una regla comparativa nueva.

UI-015 añade `MeasurementSeries`/`MeasurementSample`, datos de lectura sin
persistencia nueva. El adaptador `preparationMeasurementHistory` agrupa marcas
por origen, prueba, versión, columna/hito cuando corresponde, unidad y dirección;
no consulta una definición editorial mutable. FAS resuelve dirección/unidad
exclusivamente en el catálogo íntegro de la versión almacenada. Controles válidos
`run_2000m_v1` forman series independientes. El widget elige IDs de prueba/fechas,
conserva selección y expansión durante el refresco y deriva únicamente la vista;
el cálculo puro exige fecha anterior estricta y pertenencia a la misma serie.
El comparador anterior de Tropa también verifica el contexto y cada marca/estándar.
Las tarjetas usan `PageStorageKey` propio por resultado, separado del scroll.
Los programas configurables no tienen comparación mientras su snapshot carezca
de unidad/protocolo/dirección completos; no se completan desde el catálogo actual.
No cambia consultas, rutas, RLS, puntos ni algoritmos prescriptivos. Alcance y
regresiones en `docs/MEASUREMENT_COMPARISON_2026_10_08.md`.

`go` sustituye la ubicación, `push` apila un flujo temporal y `pop` vuelve; se
elige cada operación según la experiencia de usuario.

UI-008 incorpora `SectionRefreshBoundary` a Inicio, Mi plan, Perfil, Mi semana
y la raíz de Evolución. Observa la ubicación de `go_router` y pide una nueva
consulta al volver a mostrar esa pantalla, desde otra rama o tras una tarea.
No remonta la rama ni almacena datos de dominio. Los Cubits de Inicio, agenda
e historial conservan la última consulta y descartan respuestas anteriores a
la carga vigente; tampoco emiten después de cerrarse. La agenda mantiene día y
semana seleccionados, incluso si la última consulta no tenía sesiones.

UI-007 conserva el estado de cada rama de consulta y abre configuración de
programa/contexto, registro de marcas, creación de ejercicios, edición y
ejecución de sesiones en el navegador raíz. `_workflowRoute` mantiene URLs y
aplica `GoRoute.onExit` mediante un registro local al router. Cada página aporta
sus cambios actuales, guardado de borrador o estado de ejecución; el registro
no almacena widgets ni decide progresión. Los avisos distinguen descarte,
borrador recuperable y salida de una sesión sin abandonarla. Los formularios
de evaluación oficial no se reorganizaron en UI-007; UI-008 amplía la protección
a los formularios de Tropa, FAS y evaluación de programa.

UI-008 reutiliza el guard visual mediante `entrena_ui`, sin añadir dependencias
de dominio. El registro de salidas vive en cada router; los campos y snapshots
temporales pertenecen a sus pantallas. `RetainedSaveDialog` espera un callback
de persistencia y conserva el formulario y el error recuperable; no recibe un
cliente Supabase ni decide permisos. Los diálogos siguen usando el mecanismo
modal de Flutter, no se convierten en páginas con URL.

La ampliación editorial del 07/10 reutiliza el mismo componente para pruebas,
calificación, mínimos/tramos, importación, clonación y vinculación de estrategia.
`RetainedSaveCancelled` distingue la revisión previa cancelada de un fallo de
persistencia: conserva el formulario y no presenta un éxito o error falsos.
La recarga de las consultas ocurre después de cerrar por éxito. Los futuros de
recarga observan errores desde su creación para que un fallo inmediato no quede
sin manejar antes de la siguiente suscripción de `FutureBuilder`; este conserva
su presentación de error. Los valores y reglas enviados al repositorio no cambian.

El admin usa `MaterialApp.router` y `go_router` (misma versión resuelta que la
app del deportista). Sus rutas identifican programas, sesiones y pruebas por
ID y recargan mediante repositorios, sin depender de `extra`. Se comprueba
acceso antes de resolver páginas editoriales; los recursos se verifican contra
su catálogo/programa. El guard de sesión redirige al acceso al cerrar sesión,
pero nunca sustituye RLS ni los permisos de las RPC existentes. Cambiar un ID
de URL renueva el loader; volver a un listado conserva búsqueda y selección.
Renovar el token de la misma cuenta conserva navegación; cambiar identidad
recrea el router del admin para no reutilizar consultas ni formularios de otra
cuenta. La fuente `cupertino_icons`, ya usada por el deportista, se incluye
también en admin para los iconos de las dependencias adaptables de navegación.

UI-014 organiza el detalle admin con un índice de scroll y tres grupos en la
misma página. Las secciones permanecen montadas; pulsar el índice no crea rutas,
reinicia consultas ni descarta formularios. Los destinos a sesiones, baremos y
simulación conservan go_router y sus comprobaciones. Cada prueba tiene su propia
`PageStorageKey`, distinta de la del scroll: el estado desplegado no puede leer
la posición numérica del contenedor como un booleano. Los reintentos renuevan
únicamente las consultas afectadas. Los selectores adaptables y el texto «Ver
baremo» de publicados no alteran mediciones, persistencia ni permisos existentes.

STR-033 aporta `TrainingContext` y su repositorio en `training_plan`. Su
adaptador de datos lee la RPC propia `get_training_context_settings` y escribe
con el contrato existente `save_performance_context`. Perfil y programa
comparten `TrainingContextFields` de presentación y el contexto por usuario;
las preferencias generales antiguas solo aportan ayuda inicial. El cuestionario
integrado de carrera reutiliza disponibilidad sin duplicar la dosis ni el
planificador; sus mediciones específicas conservan su contrato.

El panel de Inicio compone datos de evaluación, contexto actual y preferencias
legadas mediante un caso de uso propio. El contexto actual tiene prioridad
sobre el registro antiguo; un programa ya iniciado conduce a su continuidad
automática. También lee la semana natural de la agenda para presentar siete
días compactos y abrir la fecha elegida sin duplicar las acciones de edición de
`Mi semana`. Sin programa iniciado, sus pasos cubren elegir preparación,
completar evaluación/disponibilidad, solicitar revisión profesional o esperar
reglas deportivas validadas. No calcula un porcentaje de progreso ni presenta una
prescripción que el dominio todavía no pueda justificar.

Mi plan reutiliza `GetPreparationOverviewUseCase` y `DashboardCubit` sin añadir
consultas a Supabase en widgets ni un coordinador nuevo. `TrainingHubEntry`
instancia el Cubit al visitar `/plan`, evitando la consulta de resumen cuando se
entra directamente a una ruta hija. Tras esa visita conserva la instancia; su
frontera de refresco consulta al volver. El router observa `AuthCubit` y la clave
incluye el usuario: cambiar identidad cierra el Cubit anterior, mientras renovar
la sesión de la misma cuenta lo mantiene. La comprobación de permisos sigue
perteneciendo al servidor. `PreparationNextStepCard` y los nombres de estado son
presentación compartida entre Inicio/Mi plan; los criterios de dominio se mantienen.

## Verificación

Después de cambios materiales se ejecutarán análisis estático y pruebas
relevantes. Tienen prioridad las pruebas de dominio, progresión, permisos,
versionado, persistencia de sesión y regresiones observadas.
