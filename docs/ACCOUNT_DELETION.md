# Eliminación de cuentas de EntrenaOP

## Alcance y decisión

La identidad de Supabase Auth es común para deportista y Trainer. La solicitud
se inicia desde Ajustes del deportista, Mi cuenta de Trainer (también sin acceso
profesional) y la ruta web `/account-deletion` del portal. En Admin aparece la
cola restringida al responsable de Cuentas y Pro. El usuario confirma el alcance,
escribe `ELIMINAR` y valida su segundo factor si tiene MFA. El servidor comprueba
la identidad, la sesión y la confirmación. La solicitud es idempotente y entrega
una referencia aleatoria consultable sin la cuenta anterior.

Javier confirma que la eliminación de un preparador termina su servicio y las
próximas renovaciones, conservando el historial de sus alumnos. El periodo
pagado no origina un reembolso automático; se tramitan las devoluciones que
correspondan legalmente. Al eliminar un alumno, sus resultados personales se
retiran y los datos de otros alumnos y la biblioteca ajena se preservan.

## Arquitectura

`packages/trainer_access/lib/account_deletion/` comparte el contrato Dart, el
adaptador RPC autenticado y el diálogo. Deportista y Trainer inyectan los
adaptadores desde sus composiciones. Admin usa su propio contrato de gestión. El
diálogo permite conservar la referencia y cerrar sesión usando la gestión de
sesión existente. El portal distingue la recepción, la retirada local de la
cuenta con comprobaciones externas pendientes y la finalización.

`account_deletion_private` contiene la cola durable, las comprobaciones y el
procesamiento. Las RPC propias comprueban `auth.uid()`, sesión, cuenta y MFA;
las administrativas comprueban `can_manage_pro_accounts()`. Las capacidades
internas solamente se conceden al servicio. El justificante por referencia
muestra estado, si la identidad local se ha retirado y fecha de finalización.
No expone el correo, los datos de compra ni el identificador de Auth.

## Plazo de consulta del justificante · 29/12/2026

Activado en Dev, sin desplegar en producción. La referencia continúa
operativa mientras la solicitud esté pendiente, incluso en revisión externa.
Transcurridos 180 días exactos (4.320 horas) desde la finalización, la
consulta pública devuelve el mismo resultado que una referencia inexistente.
La caducidad se aplica desde la consulta aunque se retrase el mantenimiento.
Es un plazo operativo para acreditar el resultado, no un plazo fiscal.

La migración `20261229120010` incorpora la caducidad y una función privada de
limpieza. Antes de aplicarla, revisar las bajas antiguas y marcar en la tabla
privada de solicitudes las que precisen conservación interna mediante
`retention_hold=true`. Mantener el motivo y la revisión del bloqueo bajo
control del responsable fuera del justificante. Una vez resuelto el motivo,
retirar el bloqueo. Este indicador no amplía la consulta pública.

Tras revisar el entorno y los avisos, se activa por separado el programa
`supabase/operations/account_deletion_retention_schedule.sql`. A las 03:17
del reloj de cron se retiran hasta 500 solicitudes vencidas al día. Comprobar
el estado del trabajo y la acumulación de bajas pendientes de limpieza.
Las filas bloqueadas por otra transacción pasan al siguiente ciclo. Las
solicitudes con archivos de compras, retención interna o referencias
restrictivas permanecen protegidas. Si se introduce una FK con cascada o
diferible, el mantenimiento se detiene hasta revisar sus consecuencias.

La limpieza no toca las identidades retiradas, los perfiles históricos,
sesiones, mensajes, medios, pruebas comerciales ni moderación. Los plazos
aplicables a esas categorías requieren su propia decisión y comprobación.

Verificación en una copia local aislada de PostgreSQL 17 con 362 migraciones.
Pasaron `account_deletion_requests.sql`, `account_deletion_shared_history.sql`,
`account_deletion_media_history.sql` y `account_deletion_receipt_retention.sql`.
La nueva prueba termina con ROLLBACK y cubre el instante de vencimiento,
estados abiertos, privilegios, compras, FK, liberación de bloqueo, repetición
y dos lotes para 501 filas. Se comprobó el registro de la programación con
el sustituto local de cron. Dev confirma la migración 20261229120010
en ambos historiales y el trabajo diario activo. Al programarlo no había
ningún justificante vencido. No se ha observado aún el primer ciclo real.
Ver también el [control mensual de revisión](RETENTION_REVIEW.md).

### Identidad histórica y seguridad

- Un perfil vivo tiene `auth_owner_id=id` con FK a Auth. Una referencia de
  historial tiene `auth_owner_id` nulo y `retired_at` informado. El trigger
  impide reconvertir una referencia histórica en una identidad autenticable.
- Las FK históricas explícitas del esquema se comprueban al finalizar la
  transacción. Se elimina Auth y su perfil anterior con las cascadas personales
  vigentes; se crea una referencia genérica `Cuenta eliminada` únicamente si
  siguen existiendo consumidores históricos o justificantes comerciales.
  Las versiones, identificadores y datos de otro titular conservan su vínculo.
- El marcador privado de identidades retiradas impide volver a usar un JWT
  antiguo. PostgREST comprueba el marcador antes de ejecutar RPC y se añaden
  políticas RLS restrictivas para las superficies de tablas y Storage/Realtime.
  Las notificaciones tardías de tienda no pueden recrear un cliente local ni
  concederle Pro. El acceso profesional y comercial se mantiene deshabilitado.
- La referencia profesional inactiva permite que las consultas históricas de
  formularios, simulacros y vídeos sigan devolviendo datos por las RPC normales.
  Su titular ya no posee sesión, biblioteca privada ni autorización profesional.
- Un borrado directo de Auth que tenga referencias históricas queda bloqueado
  por las FK. Debe ejecutarse el recorrido de eliminación, que resuelve el
  historial y comprueba la integridad en la misma transacción. Si una
  dependencia impide concluir, el subbloque revierte sus cambios y la solicitud
  queda en revisión.

### Datos de entrenamiento y contenido compartido

El trabajador reutiliza el cierre de relación habitual y sus llaves. Los nuevos
vínculos y órdenes comerciales se bloquean al solicitar el borrado. Se cierran
las etapas, se preservan las sesiones y resultados de los alumnos restantes y
se cancelan las pautas futuras según su contrato habitual. Se retiran las
actividades, respuestas y credenciales propias del titular eliminado. Las
conversaciones conservan los mensajes del otro interlocutor y las indicaciones
profesionales existentes dirigidas a alumnos vivos, con autoría genérica. Se
retiran los mensajes personales del titular eliminado cuando no forman parte del
historial profesional de un alumno vivo.

El catálogo conserva versiones utilizadas por agenda, ejecución, entregas,
programas, formularios, simulacros y recursos publicados, junto con sus versiones
antecesoras. Se reutilizan las llaves, comprobaciones de referencias y marcas
de eliminación de la papelera, incluidas las referencias JSON de trabajos en
curso y snapshots externos. Se purgan los recursos privados sin consumidores
confirmados y los recibos de edición propios. Una referencia no resuelta
conserva los datos hasta una revisión segura. Los datos personales del perfil y
de la ficha pública se retiran. Los registros de terceros y los justificantes
necesarios conservan una referencia seudónima.

### Suscripciones y medios externos

- **Stripe:** el trabajador adquiere la misma lease del circuito comercial,
  bloquea nuevos Checkouts y cambios de plan de la cuenta en eliminación y
  verifica la cuenta, el cliente, el entorno Sandbox y la vinculación a la orden.
  Expira Checkouts abiertos o cancela la suscripción, incluida la agenda de
  cambio programado, sin factura final ni prorrateo automático. Los recibos,
  devoluciones y contracargos se conservan; los avisos posteriores pueden
  conciliar la evidencia pero no reabrir el acceso. Una orden de resultado
  incierto continúa pendiente del conciliador y se comprueba posteriormente.
- **Apple/Google y RevenueCat:** la eliminación de EntrenaOP no cancela la
  renovación de una tienda, que se gestiona en su canal de contratación. La
  cuenta local se retira aunque exista una compra de tienda. Se conserva la
  evidencia mínima interna de compra asociada al justificante aleatorio y se
  verifica la retirada del cliente RevenueCat después de retirar Auth.
  La API v2 comprueba la identidad canónica y los alias de todas las páginas,
  y confirma la ausencia con un GET que no crea clientes. Un alias personalizado
  de otra cuenta mantiene la comprobación en revisión; el trabajador nunca
  borra el cliente compartido automáticamente. La solicitud se puede reevaluar
  tras resolver la desvinculación con el proveedor.
- **Garmin:** se inicia la desconexión mediante el servicio vigente con la
  sesión del titular y se reutiliza el trabajador de revocación y su lease. Una
  revocación sin confirmar mantiene la solicitud pendiente y sus credenciales
  disponibles para completar la retirada del permiso remoto.
- **Archivos:** el trabajador utiliza la API de Storage con prefijo de titular,
  buckets permitidos y lease. Las imágenes y vídeos de ejercicios reutilizan
  el outbox de medios existente y su comprobación de referencias. La respuesta
  HTTP favorable por sí sola no acredita el borrado: se verifica la desaparición
  del objeto. La foto que pertenece al preparador y sigue en un historial se
  conserva con el recorrido siguiente.

### Fotos y vídeos históricos

1. El servidor selecciona una imagen reservada y subida por el preparador con
   referencias protegidas. La copia recibe un nombre aleatorio en `history/`
   dentro del mismo bucket privado. Las series conservan su clave original.
2. El adaptador Storage lee el original, copia sin sobrescribir y compara todos
   los bytes. PostgreSQL comprueba la reserva temporal, la versión, el tipo, el
   tamaño y que ambos campos de propietario de la copia estén vacíos. Registra
   su identidad y SHA-256 antes de permitir que el servicio retire el original.
   Ante un corte se vuelve a verificar la misma copia. Un cambio de bytes, un
   objeto ajeno o una reserva caducada mantienen la solicitud en revisión.
3. Deportista y Trainer firman las rutas originales. Solo cuando falta alguna
   consultan `resolve_trainer_history_images` por lotes de hasta cien. El
   adaptador de datos compartido devuelve las URL firmadas por la clave original.
   La RPC y RLS de Storage aplican los permisos históricos de cada imagen.
   Antes de activar la retirada física de originales hay que distribuir esta
   lectura en los clientes que consultan las sesiones y comprobar su versión.
4. Los clips de técnica conservan su autoría al retirar al preparador. Solo la
   solicitud del deportista que los grabó habilita la excepción del historial de
   técnica. Se cruzan alumno, pauta, preparador, ejecución y serie cuando
   existen. El trabajador de medios conserva las demás protecciones, verifica
   la identidad de Bunny y confirma la ausencia antes de liberar el clip. Un
   fallo deja pendiente la cuenta y permite reintentar. El registro del vídeo
   y sus comentarios se retiran antes de sus sesiones para respetar sus FK.

## Verificación y límites de publicación

La migración `20261223215349_account_deletion_requests.sql` permanece local.
Se ejecuta junto con las pruebas SQL de eliminación, historial y medios
(`account_deletion_requests.sql`, `account_deletion_shared_history.sql` y
`account_deletion_media_history.sql`) en una transacción `ROLLBACK` sobre Dev.
El recorrido con dos alumnos ejecuta las RPC reales de asignación, programa,
resultados, formularios, simulacros y conversaciones. Tras borrar al primer
alumno y al preparador se compara la evidencia del alumno superviviente, se
consultan sus resultados desde las RPC y políticas normales y se comprueba que
el JWT antiguo no puede leerlos. La prueba de medios verifica que una imagen
histórica de otro alumno se conserva y que un medio privado solo se elimina tras
la confirmación del trabajador existente. Estos guiones SQL utilizan referencias
ficticias para pagos y respuestas de proveedores.

El historial remoto de migraciones de Dev coincide con el local hasta
`20261223201041`. La migración de eliminación sigue sin aplicar. Además de los
tres contratos específicos, veintidós contratos SQL de regresión relacionados han
pasado con `ROLLBACK`. Para el ensayo de RevenueCat se parte de la configuración
deshabilitada dentro de su transacción y Garmin se comprueba por separado para
evitar que la duración de otros ensayos altere la caducidad simulada. Las pruebas
existentes `trainer_private_programs.sql` y `trainer_student_notices.sql`
han pasado tras corregir dos condiciones del ensayo que también fallaban en el
esquema Dev anterior: el horario de silencio dependía de la hora de ejecución y
el resultado esperado omitía dos campos vigentes del contrato de avisos.

El análisis estático pasa en Deportista, Trainer, Admin y `trainer_access`.
Pasan 2.036 pruebas Flutter en Deportista (una omitida), 479 en Trainer, 424 en
Admin (dos omitidas), 33 en `trainer_access` y 438 pruebas Node de las funciones
Edge. Se incluye el recorrido de confirmación, MFA, recuperación del justificante
y salida de sesión, incluso con ampliación de texto de la interfaz.

En Dev se verificaron Auth y Storage por HTTP con usuarios y archivos sintéticos
que se retiraron al terminar. El ensayo de copia en el bucket de fotos privadas
confirmó igualdad byte a byte, retirada de la propiedad personal, reintento
tras perder la confirmación y lectura posterior. La sobrescritura de la misma
ruta conservaba el propietario original. La prueba SQL aplica la guarda del
bucket profesional y comprueba la lectura desde el alumno y el rechazo de un
tercero. La prueba cruzada compara los vídeos y sus correcciones tras dar de
baja primero a otro alumno y después al preparador. También se ensayan errores
del proveedor con reintento y acuse simulado.

El trabajador y la función de limpieza de medios pasan `deno check`. El
manejador HTTP se ejecutó en Deno local con Auth y Storage de Dev. Un adaptador
de ensayo redirigió las RPC a consultas SQL reversibles y reprodujo el estado
tras la retirada del archivo. Ambas transacciones se revirtieron.

En un segundo ensayo local se aplicaron las 357 migraciones de la aplicación
en PostgreSQL 17.6 con tablas de plataforma de prueba y sustitutos de pg_net
y cron. Pasaron los tres guiones SQL de baja. PostgREST 14.5 y el manejador
HTTP en Deno trabajaron sobre la misma base, con transacciones independientes,
JWT locales, tickets SQL de un solo uso y respuestas simuladas de proveedores.
Se comprobó la secuencia siguiente:

- Solicitud duplicada, MFA, rechazo de acceso ajeno, bloqueo de la sesión
  anterior y del segundo uso del ticket.
- Copia corrupta y fallo al retirar el original. Tras el reintento, el alumno
  conservaba su serie y accedía a la copia verificada. Un tercero carecía
  de acceso.
- Sin clave de RevenueCat o con otro titular entre los alias, la solicitud
  queda pendiente sin ordenar la eliminación del cliente. Tras el reintento
  administrativo, el justificante solo se completa al confirmar la ausencia
  del cliente simulado.
- Stripe simulado canceló la suscripción y perdió la respuesta. El trabajador
  conservó la identidad hasta reconfirmar el estado, efectuó una única
  cancelación sin prorrateo ni factura final y conservó la orden comercial.
  La cola terminó vacía.

En un tercer recorrido se conectó el mismo trabajador local a la API v2 de
RevenueCat. Se comprobó la ausencia previa del UUID de prueba, se creó un cliente
sintético sin compras y se comprobaron su titular y sus alias. Tras una única
petición de eliminación aceptada, la consulta inmediata aún devolvía el cliente
(200). El ensayo bloqueó nuevas peticiones de borrado y mantuvo el justificante
pendiente. Al reanudar la misma solicitud, dos lecturas confirmaron la ausencia
(404) y el trabajador finalizó la baja. Tras reiniciar PostgreSQL y PostgREST,
los tres justificantes constaban como completados y la cola estaba vacía. El
alumno conservaba acceso a su foto histórica y un tercero seguía sin acceso.
La comprobación se hizo sobre la serie de la prueba vinculada a esa foto.

### Ensayo de baja con proveedores de prueba

Se mantuvo la migración en el entorno aislado. Las funciones existentes en Dev
atendieron únicamente a cuentas recién creadas para el ensayo. Se retiraron los
permisos temporales, los objetos y las identidades de prueba al terminar.

- **Supabase.** Auth con TOTP, PostgREST y Storage de Dev verificaron la
  reserva, subida y lectura de dos imágenes sintéticas, una en el bucket
  profesional y otra en el de perfil. El trabajador local utilizó un adaptador
  de prueba para solicitar la retirada en Dev y sincronizar el resultado
  con el PostgreSQL aislado. Una respuesta 200 simulada que dejaba el objeto
  registrado mantuvo la cuenta pendiente. Después de verificar la ausencia de
  ambos recursos, se comprobó la baja en la base aislada. El ensayo retiró
  la identidad temporal de Dev mediante la API de Auth y comprobó que la
  sesión anterior fallaba. Los servicios emplearon bases distintas.
- **Programación.** En Dev se comprobaron pg_cron, la espera de dos minutos,
  la cola de pg_net, la exclusión de despachos simultáneos y el consumo único
  del ticket en una transacción revertida. Se verificó después que no quedaban
  horario ni petición en cola. Solo se observó en ejecución real la tarea de
  medios ya instalada. El procesamiento de bajas y la entrega HTTP de sus
  tickets se ejercitaron en local.
- **Stripe.** En el entorno de pruebas de la plataforma, con un titular nuevo
  y una suscripción en prueba, se comprobaron los metadatos de pertenencia y
  los parámetros de cancelación emitidos por el proceso. Se ejecutó la orden
  con el conector de Stripe. El ensayo retuvo la respuesta para forzar la
  recuperación en otra petición. La lectura posterior confirmó la cancelación
  y permitió completar la baja sin repetirla. Se conservó la orden y la factura
  de prueba tenía cero euros pagados y pendientes. El enlace por conector deja
  pendiente la prueba directa con la clave del trabajador en Edge.
- **Bunny Stream.** Con el servicio de Dev se reservó un identificador remoto
  sin transferir vídeo. Se comprobó la espera mientras la firma de carga
  estaba vigente y se adelantó la caducidad solo para esa reserva vacía.
  La tarea de medios confirmó el borrado en un intento. En local, el GUID
  erróneo y una confirmación tardía se simularon con el manejador de medios y
  PostgREST. El alumno conservó su clip al eliminar al entrenador. Al retirar
  al propio alumno la cola esperó al 404 sin repetir el DELETE. La comprobación
  de la baja de un entrenador con reserva vacía se incluye en
  `account_deletion_media_history.sql`. La retirada administrativa directa
  por Auth en el esquema anterior encuentra la FK del vídeo. El ensayo retiró
  la reserva ya eliminada con el perfil sintético antes de retirar Auth.
- **Garmin.** Con una identidad temporal y MFA se comprobó el inicio OAuth
  en la función Dev, la redirección al consentimiento, el rechazo simulado,
  el bloqueo de la segunda utilización del retorno y la salida sin permisos.
  El servicio local ejercitó renovación del token, identidad ajena, error 503
  y reintento con respuestas HTTP simuladas del proveedor. Mientras la
  revocación quedó pendiente, el usuario conservó su identidad y perdió
  permisos de lectura y envío. Tras confirmar se retiraron las credenciales.
  La prueba de identidad ajena y recuperación se conserva en
  `account_deletion_requests.sql`.

### Repetición aislada del 28/12/2026

Se reconstruyó PostgreSQL local desde cero con las 357 migraciones y se
ejecutaron 25 pruebas SQL transaccionales. Se probaron las dos funciones de
baja y limpieza de medios con PostgREST y Deno locales. Se simularon los
servicios de la plataforma y las respuestas externas en este ensayo.

- Doce peticiones simultáneas de la misma cuenta produjeron una sola baja y
  una referencia. Un proceso cuyo turno había caducado no pudo confirmar el
  trabajo de su sustituto. La prueba queda en `account_deletion_requests.sql`.
- Una sesión antigua perdió el acceso. El alta posterior con el mismo correo
  no heredó la solicitud. Se conservó el historial y los medios del alumno.
- Al perderse la respuesta de Stripe se comprobó la cancelación sin repetirla.
  Los clientes compartidos de RevenueCat quedaron en revisión. Se comprobó
  la recuperación tras fallos de Garmin y de limpieza de medios.

Las baterías de las tres aplicaciones y del paquete compartido sumaron 2992
pruebas superadas y tres omitidas. Las funciones pasaron 444 pruebas en Node.
Estos totales incluyen regresiones generales. No se desplegó la baja.

Se ejecutó el SQL de activación sobre un programador simulado y se invocó
el comando registrado. Se verificaron el estado inicial deshabilitado y la
espera previa al procesamiento. No se comprobó el disparo periódico real.
Ante respuestas 401 y 429 de Garmin se mantuvo la baja pendiente sin permisos
de lectura ni envío. El reintento completó la revocación al recibir confirmación.
Si ambas credenciales caducan no hay llamada a Garmin. El ensayo restableció
artificialmente la vigencia para continuar. Este caso requiere revisión y
no acredita recuperación automática.

### Conexión y revocación reales de Garmin · 28/12/2026

En Dev, una identidad temporal con Pro y MFA completó la autorización
de Garmin. La conexión alcanzó
`connected`. La función existente de desconexión respondió HTTP 200 y se
verificó `disconnected` sin permisos de lectura ni envío, credenciales,
verificador ni identificador de Garmin. Se retiraron el acceso Pro temporal
y la identidad de prueba de EntrenaOP. Se comprobó que la cuenta preexistente
con el correo utilizado en Garmin conservaba su estado anterior.

Después de la desconexión directa se probaron dos identidades temporales
adicionales. Una quedó en revocación pendiente tras un 403 al consultar
permisos y la otra se conectó. En ambas, la solicitud de baja local disparó
un adaptador de ensayo que llamó a la desconexión real de Dev para la misma
identidad. Solo tras verificar la retirada de credenciales se confirmó el
paso local y se comprobó el justificante. Se retiraron las dos identidades
temporales. El ensayo usa bases separadas y acelera el programador local.

**Permisos parciales comprobados.** En el navegador del ensayo, el valor
accesible 1 correspondía al interruptor gris a la izquierda y 0 al azul a
la derecha. Se había interpretado al revés la selección de la prueba con
`can_read=true` y `can_send=false`. La captura de control permitió verificar
la selección opuesta antes de guardar. Con Activities apagado y Training
encendido, el retorno, seis consultas de estado y la base de Dev coincidieron
en `can_read=false` y `can_send=true`. No se invirtieron los permisos en el código.

La baja local de esta nueva identidad disparó la desconexión a través del
adaptador y se verificó la revocación en Dev antes de completar el justificante.
Se eliminaron la concesión Pro y la cuenta sintética. No se solicitaron
actividades ni se enviaron sesiones. En futuras pruebas verificar la posición
visible de ambos controles y contrastarla con el estado obtenido.

### Baja integrada en Supabase Dev · 28/12/2026

Se aplicó únicamente la migración `20261223215349` tras un ensayo reversible.
Las 357 migraciones quedaron alineadas. Las tres pruebas de solicitudes,
historial compartido y medios pasaron también después del despliegue, con
reversión. Incluyen la baja de un alumno y después del preparador, con
comprobación de las sesiones, resultados y medios del otro alumno.

Se desplegó `account-deletion-worker` en Dev, con acceso a RevenueCat
configurado. Se usaron dos cuentas temporales de Auth con segundo factor,
foto privada y Garmin. La primera conexión quedó pendiente de revocación.
La segunda autorizó solo entrenamientos. El envío duplicado de la solicitud
devolvió la misma referencia. En ambos ensayos se adelantaron los vencimientos
exclusivamente de la solicitud en prueba y se ejecutó el despachador mediante
pg_net sin activar el horario general. Se verificaron la desconexión de Garmin,
la retirada de la foto, el borrado de Auth y la comprobación de RevenueCat.
El segundo ensayo confirmó además que la sesión anterior recibió HTTP 403.
Se conservaron los justificantes finalizados sin identidad. No se usaron
cuentas preexistentes para solicitar bajas.

Un intento directo y otro con el despachador deshabilitado recibieron HTTP
403. La vía verificada para operar en Dev es el ticket de un solo uso emitido
por el despachador habilitado, que debe seguir habilitado hasta consumirlo.

Una tercera baja en Dev se completó automáticamente en 124 segundos, sin
adelantar los plazos. El horario temporal se limitó a esa solicitud. La
sesión anterior recibió HTTP 403. Se retiró el horario y se deshabilitó el
despachador. Quedaron tres justificantes sin propietario, ninguna solicitud
pendiente y las seis cuentas protegidas presentes.

### Cancelación de Stripe y archivo compartido en Dev · 28/12/2026

Se crearon dos suscripciones de prueba de Básico sin tarjeta, vinculadas
directamente a pedidos de cuentas temporales, sin pasar por Checkout. En
ambas bajas la función desplegada canceló la suscripción en Stripe, sin
cobro ni saldo pendiente. La primera conservaba el estado local activo con
la identidad retirada. Se concilió ese pedido concreto tras releer Stripe.
La migración `20261228130500` registra la cancelación del pedido cuando
el trabajador confirma la suscripción identificada bajo la reserva vigente.
La segunda baja actualizó ambos estados automáticamente. Los recibos y el
periodo pagado se conservan. Se repitieron los tres ensayos SQL con reversión
y las 17 pruebas del trabajador, compras y cancelación.

En un ensayo con dos cuentas temporales se verificaron las ocho repeticiones
del alumno, el permiso de lectura y la igualdad de los bytes antes y después
del archivado. La primera petición HTTP directa del alumno devolvió 503.
Se comprobó la autorización por SQL y el contenido por separado en Storage.
Se repitió el recorrido con otra pareja de cuentas y enlaces firmados como
en la app. El alumno descargó la imagen idéntica antes y después de la baja
del preparador y mantuvo sus ocho repeticiones. Se retiraron ambas cuentas.
Al cerrar quedaron nueve bajas completas y ninguna pendiente en Dev, con
el despachador deshabilitado y sin horario general de eliminación.

### Repetición manual desde la app

1. Preparar en un entorno aislado una cuenta de EntrenaOP desechable con
   acceso Pro de prueba y una cuenta Garmin separada sin datos personales
   de entrenamiento. Comprobar el entorno y la identidad antes de continuar.
2. En Perfil → Dispositivos y conexiones → Gestionar Garmin → Conectar Garmin,
   autorizar la cuenta de prueba. Volver a la app y actualizar el estado.
3. Sin desconectar Garmin manualmente, solicitar la baja de la cuenta
   desechable desde Perfil → Ajustes → Eliminar mi cuenta. Guardar la referencia.
4. Verificar la retirada del permiso en Garmin, la ausencia de credenciales
   en el servicio, el justificante y el acceso al historial del alumno de
   control. Si la revocación queda pendiente, no dar el ensayo por superado.

### Trainer local conectado a Dev · 28/12/2026

Se comprobó en navegador la consulta sin sesión de una referencia finalizada,
el retorno al formulario tras iniciar sesión sin plan profesional y el bloqueo
del envío hasta escribir `ELIMINAR`. El estado anterior se limpia al editar la
referencia. Se verificaron en navegador una referencia válida y otra
inexistente. Análisis limpio y 480 pruebas de Trainer correctas, además de
19 de Perfil y 5 del diálogo común. Se envió la solicitud en Trainer y se
cerró sesión. Con la misma referencia escrita manualmente, el portal público
mostró primero la tramitación y después la finalización. El acceso posterior
fue rechazado y se verificó la ausencia de la identidad en Auth. El navegador
de prueba indicó que se había copiado la referencia, pero no se pudo validar
el pegado en su portapapeles virtual. La compilación web es local.

### iPhone físico · 28/12/2026

Javier solicitó la baja desde la instalación local Release Dev 1.53.0+130
(revisión de prueba `2d3d0ae0`). La consulta anónima pasó de pendiente a
completada con la misma referencia. Se invocó el trabajador en Dev después
de los dos minutos reglados, sin modificar fechas. Se verificaron la retirada
de Auth, cero sesiones y la desvinculación del justificante. El despachador
quedó deshabilitado. Javier confirmó que, tras reiniciar la app, el iPhone
rechazó el acceso con las credenciales de la cuenta eliminada.

Al salir, Javier observó una pantalla vacía. Una prueba de Flutter reprodujo
la pérdida de la última ruta si la navegación al acceso ya había comenzado
cuando terminaba el cierre de sesión. El diálogo compartido solo se cierra
si su ruta sigue siendo la actual. Javier repitió la baja en el iPhone con
la revisión local `a0a2f753` y confirmó que volvió al inicio de sesión sin
pantalla vacía ni reinicio.

### Pendientes de publicación

- Verificar en la entrega la navegación desde deportista y Trainer y el
  acceso al justificante.
- Para reproducir la configuración de Dev se utilizan `ACCOUNT_DELETION_REVENUECAT_PROJECT_ID` y
  `ACCOUNT_DELETION_REVENUECAT_V2_KEY` con el proyecto y los permisos limitados
  de clientes de la API v2. El identificador se copia de Project Settings →
  General Settings → Project ID. Crear en API Keys una clave secreta v2
  limitada a Customer Information → Customers → Read & write
  (`customer_information:customers:read_write`). Para el ensayo local se
  reservan ambas variables en `.env.account-deletion.local`, excluido de Git.
  Usar exclusivamente una cuenta sintética sin alias de terceros. La prueba
  local con RevenueCat acredita la retirada de un cliente sintético. Las
  cuentas temporales de Dev no tenían una compra activa.
- Revisar las identidades con permisos especiales antes del lanzamiento.
  Las identidades administrativas o de proveedores sociales
  requieren un recorrido específico antes de automatizar su eliminación. La app
  utiliza autenticación por correo; Apple y Google como proveedores sociales
  no están ofrecidos en los recorridos actuales. Estas solicitudes permanecen
  visibles y protegidas, no finalizadas por error.
- Verificar las obligaciones y plazos de conservación legal aplicables a los
  justificantes y registros de moderación, incorporar el enlace funcional del
  portal a la política pública y el URL de eliminación de Google Play después de
  la aceptación, y revisar las versiones antes de habilitar el lanzamiento.

El 28/12/2026 se activó en Dev el horario general mediante
`supabase/operations/account_deletion_dev_schedule.sql`. El programador
comprueba la cola cada dos minutos. Una solicitud nueva espera al menos
dos minutos antes de ser elegible. El programador envía un ticket efímero
de un solo uso y no comparte la clave de servicio en pg_net.

Verificación con el horario permanente en Dev el 28/12/2026. Dos envíos de
una misma cuenta nueva con segundo factor devolvieron la misma referencia.
El justificante público pasó de pendiente a completado en 197 segundos
sin ejecución manual. La identidad quedó desvinculada, la sesión anterior
recibió HTTP 403 y la cola quedó vacía. El horario permanece activo.

Referencias: [Apple, eliminación de cuenta](https://developer.apple.com/support/offering-account-deletion-in-your-app/),
[Google Play, requisito de eliminación](https://support.google.com/googleplay/android-developer/answer/13327111?hl=es),
[Supabase, gestión de usuarios](https://supabase.com/docs/guides/auth/managing-user-data),
[Supabase, eliminación de archivos](https://supabase.com/docs/guides/storage/management/delete-objects),
[Stripe, cancelación de suscripción](https://docs.stripe.com/api/subscriptions/cancel),
[RevenueCat, clientes y alias](https://www.revenuecat.com/docs/api-v2/customer).
