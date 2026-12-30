# Preparación del lanzamiento en tiendas

## Preparación local del lanzamiento

Revisión del 30/12/2026. Mantener separadas la prueba cerrada y la salida
comercial. Sin envíos ni cambios de servidor.

1. **Prueba cerrada.** La 131 de Alpha (65e19ca1) es Dev. El acceso y
   registro recibieron el lema después (d2218f73). Antes de compilar,
   cotejar los números de ambas tiendas y elegir el siguiente libre (132
   si sigue disponible). Verificar revisión, firma, edad, cuenta de revisión
   y baja desde una instalación limpia. Grabar GPS y reloj en Android.
2. **Datos.** Preparar una restauración de ensayo con datos ficticios.
   Comprobar migraciones, permisos, almacenamiento, tareas y recuperación.
   Separar catálogo y baremos de cuentas, recibos y entrenamientos de prueba.
   Conservar un punto de recuperación antes de la puesta en servicio.
3. **Aplicaciones.** APP_ENV usa development por defecto. El script
   tools/build_android_beta.ps1 carga Firebase Dev. Generar artefactos de
   distribución independientes con configuración explícita. Cotejar proyecto
   Supabase, clave pública, enlaces de autenticación, correo y notificaciones.
   Comprobar [baja y justificante](PORTAL_RELEASE.md) en el entorno de cada
   cuenta antes de cambiar destinos mientras siga habiendo probadores.
4. **Servicios.** Comprobar por separado Garmin, Bunny, RevenueCat y Stripe,
   destinos de eventos y permisos. Mantener desactivados los cobros reales.
   Repetir [el caso Apple](PRO_LAUNCH.md) con una cuenta sin tarifa especial
   y otra acreditada antes de ofrecerla. Revisar privacidad de los paquetes
   firmados, documentación comercial y recuperación antes de abrir ventas.

### Material para las tiendas

Usar la [ficha iOS](IOS_STORE_COPY.md) y el [borrador Android](GOOGLE_PLAY_CLOSED_TEST.md#ficha-de-google-play).
Capturar las pantallas reales de cada plataforma con datos ficticios y sin
avisos personales. Secuencia propuesta para ambas fichas:

| Pantalla | Texto de apoyo | Comprobación |
|---|---|---|
| Semana | Organiza tu semana | Fuerza y carrera en días distintos |
| Preparación | Revisa la sesión antes de empezar | Series y descansos de fuerza |
| EMOM | Sigue el ritmo sin tocar el móvil | Reloj, pausa y ejercicio siguiente |
| Resumen | Revisa tus resultados | Series y marcas de la sesión anterior |
| Preparador | Entrena con tu preparador | Sesión asignada por la cuenta ficticia |

Pendientes las capturas definitivas de dispositivo. Los vídeos de servicios
en primer plano se presentan por separado en Play.

[Prueba cerrada de Google Play · preparación, seguimiento y solicitud de acceso](GOOGLE_PLAY_CLOSED_TEST.md).

## Revisión de privacidad · 29/12/2026

[Inventario de datos por tienda, evidencias y bloqueos](STORE_PRIVACY_REVIEW.md).
La eliminación está implementada y probada en Dev. La política publicada,
las condiciones y el portal definitivo aún requieren comprobación antes de la
distribución comercial. Los estados de consola que siguen son históricos.

## Estado de las compras nativas · 21/12/2026

En Dev, se reciben compras nativas de Apple y Google Play vía RevenueCat.
La mensualidad de 3,99 EUR se compra, renueva, cancela y caduca con retorno a
Free en ambas plataformas. Se confirma la anualidad ordinaria en iOS, el canje
promocional en ambas plataformas y, en Google Play, la campaña de 24,99 EUR
renueva a 39,99 EUR. La anualidad militar de 34,95 EUR mantiene su precio en
la primera renovación de las dos tiendas. [Evidencia](PRO_LAUNCH.md).

Antes de habilitar ventas faltan aceptar los casos de devolución e incidencias
de pago, comprobar las modalidades y la elegibilidad militar desde la gestión
externa de suscripciones, revisar las condiciones comerciales definitivas y
preparar y validar la configuración de producción independiente. La última
comprobación de las cuentas comerciales (19/12) mostró Apple activo y la
verificación bancaria de Google pendiente; se debe revisar esta última y el
acceso a producción de Play. La primera suscripción de Apple debe enviarse
a revisión junto con una versión de la app. Trainer mantiene su cierre de
tarifas, fiscalidad y configuración de Stripe real por separado.

**Revisión directa de Play Console · 21/12/2026:** se confirma que el perfil de
pagos mantiene pendiente la verificación de la cuenta bancaria. El panel
de EntrenaOP muestra 1 de 12 tareas de configuración completadas (la ficha
de Play Store), 0 participantes en prueba cerrada y acceso a producción
bloqueado. Antes de abrir la cerrada faltan política de privacidad, acceso
para revisión, anuncios, clasificación, público, seguridad de los datos,
declaraciones gubernamentales, financieras y de salud, estado de comerciante,
categoría y contacto. Se consultó el estado sin enviar declaraciones ni
publicar una versión.

## Estado comercial y web · 19/12/2026

Javier confirma que la aplicación móvil funciona en la 126 y pide preparar
esa entrega para TestFlight externo. La web comercial ya está construida en
`website/next` y conserva su revisión de lanzamiento y su vista privada. La
consulta pública del dominio `entrenaop.es` devuelve la portada de construcción
y la política de privacidad. Las rutas públicas de Entrenadores y TGCF todavía
no están publicadas. El portal Trainer está accesible. El registro y enlace al
directorio de la maqueta apuntan al portal actual, por lo que su publicación
requiere decidir cuándo abrir esos accesos a usuarios nuevos. Javier identifica
además los programas y los vídeos de ejercicios pendientes de completar.

### Pagos de la app del deportista

- Apple: el acuerdo de apps de pago, la cuenta bancaria y los formularios
  fiscales aparecen activos en la segunda revisión del 19/12/2026. Se crea
  el grupo EntrenaOP Pro, con las suscripciones mensual y anual en el mismo
  nivel, en preparación para el envío. España se configura para las pruebas.
  [Acuerdo de apps de pago](https://developer.apple.com/help/app-store-connect/manage-agreements/sign-and-update-agreements).
- Google Play: Javier ha configurado la cuenta de comercio y comunica que queda
  pendiente el ingreso de verificación del banco. El perfil de pagos lo
  confirma como pendiente de verificar. Su confirmación corresponde al titular.
  Se crean ambos productos y se activan los planes básicos para probar la
  facturación, con 3,99 € al mes y 39,99 € al año como precios finales para
  España. Se habilita una lista de pruebas de licencia para Javier Test. Play
  confirma que EntrenaOP todavía carece de acceso a producción.
  [Perfil de pagos de Play](https://support.google.com/googleplay/android-developer/answer/3092739).
  La cuenta personal se registró en noviembre de 2026. Para solicitar acceso a
  producción, Google exige una prueba cerrada con al menos 12 probadores
  inscritos de forma continua durante 14 días. Conviene preparar ese canal
  y sus participantes mientras avanzan los pagos y el contenido.
  [Requisitos de pruebas](https://support.google.com/googleplay/android-developer/answer/14151465).
- RevenueCat: tras autorización de Javier se añade al proyecto existente
  `bb91cf72` la app `EntrenaOP (App Store)`, identificador `appa5af2c7046`, con
  una clave específica de compras. El panel confirma **Valid credentials**.
  Se añade también `EntrenaOP (Play Store)`, identificador `app4dde1c5557`, con
  el package oficial `com.entrenaOp.entrenaop`. Javier autoriza el proyecto
  dedicado `entrenaop-billing`, con Google Play Android Developer API, Google
  Play Developer Reporting API y Pub/Sub habilitadas. La cuenta de servicio
  `revenuecat-play` está activa en Play Console y tiene acceso exclusivo a
  EntrenaOP: información de la app, datos financieros, pedidos y suscripciones.
  En Cloud dispone de los roles de editor de Pub/Sub y visualizador de Monitoring
  en ese proyecto. El publicador oficial de Google Play se autoriza únicamente
  sobre `Play-Store-Notifications`. Play Console remite las notificaciones de
  suscripciones y compras anuladas a ese tema; RevenueCat confirma **Connected
  to Google** y recepción de la prueba a las 19:51 UTC del 19/12/2026. La
  validación inicial de credenciales de Play rechazó consultar suscripciones y
  permitía leer ambos catálogos; la comprobación posterior muestra **Valid
  credentials**. No fue necesario ampliar los permisos a toda la cuenta.
  [Configuración oficial](https://www.revenuecat.com/docs/service-credentials/creating-play-service-credentials),
  [notificaciones](https://www.revenuecat.com/docs/platform-resources/server-notifications/google-server-notifications).
  Se importan los dos productos Play y se registran los de Apple en RevenueCat;
  los seis productos (incluido Test Store) se vinculan al derecho Pro y a la
  oferta `default`. Tras verificar la identidad del titular en RevenueCat,
  se configura su endpoint específico para EntrenaOP en los campos Sandbox
  y producción de App Store Connect y se comprueba que los dos están guardados.
  Falta verificar la recepción de un evento de compra de Apple durante la
  prueba nativa. El destino de Supabase Dev mantiene el filtro Sandbox.
  [Notificaciones de Apple](https://www.revenuecat.com/docs/platform-resources/server-notifications/apple-server-notifications).
- Código y Dev: el cliente puede seleccionar la clave nativa de cada plataforma
  mediante configuración local móvil debug; Test Store se mantiene disponible.
  Se despliegan `revenuecat-sync` y `revenuecat-webhook` únicamente en Dev para
  recibir eventos Sandbox de las apps nativas autorizadas. El webhook real
  responde 200 al evento TEST y 401 a una petición sin autorización. Las
  compilaciones distribuidas mantienen deshabilitadas las compras. Falta probar
  compra, restauración, renovación y pérdida de acceso directamente en las tiendas.
  [Contrato Pro](PRO_LAUNCH.md).

### Trainer y publicación de la web

La contratación del preparador y los cambios de plazas ya se comprobaron en
Stripe sandbox el 14/12/2026, incluido el rechazo de pago y una renovación
con cupo reducido. Falta cerrar las tarifas, fiscalidad, condiciones y
configuración para cobro real. El cobro de los alumnos a su preparador sigue
siendo un bloque comercial independiente. [Contrato profesional](TRAINER_COMMERCIAL_CONTRACT.md#alta-pago-y-primera-pauta-en-dev--14122026).

La web preparada se conserva y se publica cuando se acuerde el alcance de
apertura. El siguiente trabajo recomendado es desbloquear las cuentas de
comercio y completar la conexión de compras nativas en Dev. Los programas y
vídeos de ejercicios pueden avanzar en paralelo sin activar ventas. Antes de
publicar la web, revisar sus enlaces y el estado de cada servicio que anuncie,
incluida la información de privacidad. [Web pública](WEBSITE.md).

## Corrección de Series y registros en la prueba interna · 25/11/2026

Play Console muestra `1.34.4` (compilación 79), revisión `e2e26b9e`, como
disponible para testers internos. Corrige los recuadros grises que ocultaban
los valores en Series y registros en Android. El paquete mantiene el entorno
Dev y la firma de subida de la beta.

El análisis de Flutter terminó sin incidencias y pasaron las 84 pruebas de
sesiones. El Samsung de desarrollo tenía instalada la compilación 78 desde
Google Play. Queda pendiente comprobar en ese móvil la actualización a la 79
y el panel de series con el paquete distribuido por la tienda.

## Actualización de la prueba interna de Google Play · 25/11/2026

Play Console muestra `1.34.3` (compilación 78), revisión `59e7ffef`, como
disponible para testers internos. La beta usa Supabase y Firebase de Dev y
conserva el enlace de adhesión existente.

La actualización permite guardar los resultados de las series directamente en
su fila, cerrar un entrenamiento con registros pendientes, repetir sesiones
pautadas, grabar rodajes con GPS y recibir avisos de ritmo durante la carrera.

Se confirmaron la firma de subida, los números del paquete, las migraciones de
Dev, el análisis limpio y 1.945 pruebas de Flutter correctas con una omitida.
El Galaxy Dev conectado ya mostraba esa versión y compilación en su instalación
local. Queda pendiente verificar la actualización de esta compilación desde
Play Store en un móvil inscrito.

## Primera prueba interna de Google Play · 20/11/2026

Javier decide comenzar por una beta privada mediante enlace. EntrenaOP ya está
creada en Play Console. Google ha procesado el AAB de desarrollo
`1.25.0-beta.1` (compilación 57), revisión `fe8e8bdb`, y muestra la versión
como disponible para testers internos. El canal figura inactivo mientras falta
la lista de correos de las cuentas de Google de los participantes. Play Console
ya habilita el enlace de adhesión. Sigue pendiente comprobar la instalación y
el arranque desde Play Store con una cuenta incluida en la lista.

Se conserva la clave de distribución asignada por Google Play. Su certificado
difiere del de las APK beta firmadas localmente. Quien tenga la APK previa
necesitará una instalación limpia para pasar al canal interno. Antes de
desinstalar, debe sincronizar lo que quiera conservar y tener en cuenta los
borradores locales. La ficha utiliza el nombre temporal del paquete hasta
completar su configuración y revisión. El alcance es la prueba interna en Dev.

## Alta personal realizada · 05/11/2026

Javier completa y paga el registro de una cuenta personal de Google Play.
La consulta de la consola confirma la cuenta creada y cuatro verificaciones
pendientes: identidad, estado de operador, acceso a un dispositivo Android y
teléfono de contacto. Crear aplicación permanece deshabilitado hasta completar
las verificaciones. El pago no acredita que la cuenta esté lista para publicar.
La declaración de operador se completa según la actividad real; no se deduce
del tipo personal de cuenta ni se decide automáticamente en este documento.

Javier solicita entender el circuito de subida. El siguiente paso es completar
esas verificaciones; después se podrá preparar la ficha y una candidata AAB
firmada para prueba interna. No se ha creado una aplicación, subido un binario
ni iniciado una distribución desde esta revisión. Se mantiene el cierre deportivo
como condición acordada para la futura subida. No se habilitan ventas.

## Alcance confirmado · 05/11/2026

Javier quiere preparar el terreno y posponer la subida hasta cerrar sesiones,
programas y preparaciones. El alcance inicial no autorizaba altas de pago;
Javier realiza posteriormente el alta descrita arriba. La preparación no
autoriza envío de binarios, activación de compras ni despliegues de producción. Google Play es
la primera opción preferida; App Store se prepara después sobre el mismo cierre
del producto. Se mantiene el circuito privado de APK y las pruebas iOS con Xcode.

Este documento organiza la preparación; no acredita una auditoría completa,
el cierre del núcleo deportivo ni la disponibilidad de una cuenta Apple.
La recomendación es fijar una primera versión publicable con criterios finitos,
en lugar de condicionar la salida a todas las ampliaciones futuras.

## Estado localizado contrastado el 05/11/2026

- Existe un producto integrado: biblioteca y sesiones personales, programas,
  preparación adaptativa, agenda, ejecución e historial. Los contratos responsables
  son [Programas](PROGRAMAS_GUIADOS.md), [Preparaciones](PROGRAMA_ADAPTATIVO.md)
  y los recorridos de [la app](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md).
- El roadmap registra análisis, pruebas automáticas y correcciones recientes.
  También conserva aceptaciones físicas pendientes. Esta revisión documental no
  vuelve a ejecutar esas pruebas ni transforma simulaciones en eficacia deportiva.
- Android tiene un circuito de APK release con firma beta estable y Dev.
  No se ha acreditado en esta tarea un AAB apto para Play ni una identidad de
  firma definitiva de tienda. [Circuito](ANDROID_BETA.md).
- `AppConfig` distingue desarrollo y producción y rechaza el proyecto Dev al
  declarar producción. Esto no acredita infraestructura productiva operativa;
  no se consulta ni modifica producción en esta preparación.
- Pro tiene compras nativas de prueba y restauración. Revisar la entrega
  comercial por separado. [Estado comercial](PRO_LAUNCH.md).
- Ajustes ofrece información de pruebas, privacidad, soporte y solicitud
  de baja. [Recorrido y límites de la eliminación](ACCOUNT_DELETION.md).

## Secuencia recomendada

### 1. Cerrar el recorrido deportivo de la primera versión

Mantener como trabajo principal sesiones → programas → preparaciones. Para cada
modalidad incluida, aceptar en dispositivo la creación/configuración, consulta,
inicio, interrupción y recuperación, registro/cierre e historial. Comprobar los
cambios de semana o fase y la continuación adaptativa cuando correspondan.
Añadir pérdida de red, reintentos y acceso Free/Pro a los recorridos afectados.

Antes de declarar cerrado el bloque, contrastar recetas, resultados, permisos y
versiones entre app, servidor y herramientas de autoría con la matriz de AGENTS.
En preparaciones, comprobar decisiones explicables y regresiones del motor;
las simulaciones no acreditan por sí solas eficacia deportiva en personas.
Los dispositivos se anuncian solo para capacidades realmente aceptadas. Una
ampliación de relojes, formatos o estrategias puede quedar para después sin
impedir publicar las capacidades ya verificadas.

### 2. Preparar los requisitos de salida

- Concretar titular/editor, cuenta personal u organización e identidad de app
  antes de registrar la ficha. Conservar y respaldar el material de firma;
  revisar la actualización de las APK existentes antes de elegir firma Play.
- Verificar la eliminación y la conservación de historiales en el entorno de destino.
- Contrastar el inventario de datos con los binarios y completar las declaraciones.
- Completar las compras nativas, restauración, gestión de suscripción y
  recuperación de conciliación antes de vender Pro. No presentar Test Store
  como aceptación del sandbox de Apple o Google. Cualquier alternativa de salida
  sin ventas requiere acuerdo explícito; no se cambia ahora el modelo comercial.
- Preparar la lista de configuración productiva, recuperación de cuenta, enlaces,
  notificaciones, conexiones, soporte y copias/restauración. Su implantación y
  comprobación en producción quedan para un bloque expresamente autorizado.
- Redactar ficha, descripción y notas para revisión; capturas finales y cuenta de
  revisión se preparan sobre el alcance estabilizado, sin anunciar trabajo futuro.

Esta fase puede avanzar documentalmente mientras se cierra el núcleo. No supone
abrir a la vez todas las implementaciones anteriores.

### 3. Validar una candidata y entonces distribuir

Cuando Javier decida iniciar la distribución: verificar cuentas y requisitos
vigentes, generar el artefacto firmado, ejecutar la matriz de comprobación y
aceptar los recorridos en Android/iPhone. Empezar por prueba interna de Play;
si corresponde a la cuenta, completar después la prueba cerrada requerida antes
de solicitar acceso público. Preparar TestFlight/App Store en el bloque posterior.
Separar en todo momento prueba privada, publicación pública y ventas.

## Referencias de tienda consultadas el 05/11/2026

- [Pruebas de Google Play](https://support.google.com/googleplay/android-developer/answer/9845334).
- [Prueba cerrada para cuentas personales nuevas](https://support.google.com/googleplay/android-developer/answer/14151465).
- [Eliminación de cuenta en Google Play](https://support.google.com/googleplay/android-developer/answer/13327111).
- [Declaración de salud en Google Play](https://support.google.com/googleplay/android-developer/answer/14738291).
- [Eliminación de cuenta en Apple](https://developer.apple.com/support/offering-account-deletion-in-your-app/).
- [Revisión de Apple](https://developer.apple.com/app-store/review/guidelines/).

Revalidar estos requisitos al preparar la candidata. No equivalen a una revisión
jurídica ni garantizan la aprobación por las tiendas.
