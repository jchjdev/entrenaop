# Desarrollo iOS en macOS

## Canal habitual del iPhone de Javier

Desde el acuerdo del 19/12/2026, los cambios pequeños se prueban primero
localmente en Xcode (simulador o iPhone conectado con firma compatible).
Las entregas verificadas se agrupan en TestFlight interno y se conserva la
distribución externa para versiones estables acordadas. Las pruebas que
requieren la firma de distribución o un iPhone no accesible localmente pueden
justificar otra entrega interna. [Flujo e identidad](APP_BUILD_IDENTITY.md#flujo-de-pruebas-y-versiones--19122026).

La 113 se instaló directamente desde el Mac mini para verificarla y quedó sin
enviar a Apple por indicación de Javier. La 126 (`1.52.2`) queda como punto de
partida del nuevo flujo, publicada en las dos pruebas internas y con la firma
y subida de iOS verificadas mediante la API de App Store Connect.

## TestFlight interno para validar Pro incluido · 21/12/2026

Javier solicita excepcionalmente distribuir la siguiente revisión al estar su
iPhone fuera del alcance de Xcode. Se prepara `1.53.0+128`, revisión
`07bf6b323e108fd66fb0dc75980b2562fa4d15a1`, con Supabase y Firebase Dev, avisos
habilitados y compras nativas deshabilitadas. Análisis Flutter limpio y 2.030
pruebas raíz correctas (una omisión previa). La revisión permite comprobar
Pro incluido por Trainer sin iniciar una compra personal.

El Mac mini tenía la sesión bloqueada; el primer Archive firmado devolvió
`errSecInternalComponent` en PhoneRunWidget. Un Archive sin firma pudo exportarse
por API, pero perdió los permisos de Salud y APNs. Se conservó ese Archive y
se preparó una copia con firma ad hoc de preparación y los entitlements de los
dos productos del Archive 127, comprobados contra la configuración vigente.
Xcode exportó la copia con la firma oficial Apple Distribution por API. Antes de
subir se verificaron la firma profunda, versión, compilación, revisión limpia,
entorno Dev, APNs de producción, Salud y entrega en segundo plano, widget
128, actividades en directo y ausencia de permiso de depuración. SHA-256 de la
IPA verificada: `99b2afc74cb8755103180abb1f8015b7916ca293332c3f02b2d60ac3f3b72f5a`.
La copia de compilación aislada preserva las modificaciones locales de Xcode.

Apple recibió la entrega `8330b459-4548-4b6e-84ae-874e4fc3392f` y completó su
procesamiento sin errores ni avisos. Se mantuvo la declaración de cifrado no
exento de 126/127, `false`, tras cotejar dependencias y cambios de criptografía.
App Store Connect confirma `VALID`, `INTERNAL_ONLY`, `IN_BETA_TESTING`, avisos
automáticos y pertenencia al grupo «Beta Testers EntrenaOp Interno». La instalación
física queda pendiente de Javier. Android no se distribuyó en esta entrega.

## Pruebas nativas de compra en una beta interna

El 29/12/2026 se instaló por cable en el iPhone de desarrollo la revisión
`7881c20a` (1.53.0+130). Se cotejaron los archivos de la copia local con
Git, la firma y la revisión incrustada en App.framework. Comparar por
revisión, ya que el número coincide con TestFlight. Esta prueba local
conserva la verificación de tienda de pruebas de Apple. Si la transacción
de aplicación no lo acredita, la compra se bloquea. Queda por contrastar
la selección de grupo con la hoja de Ajustes en el dispositivo.

La entrega interna específica de iOS puede habilitar compras con
`APP_ENV=development`, la clave pública nativa de Apple de Dev y
`APPLE_SANDBOX_DISTRIBUTION=true`. En iOS 16 o posterior, el adaptador exige una
transacción de aplicación verificada por StoreKit cuyo entorno sea Sandbox antes
de iniciar el SDK de compras. Sin confirmación se bloquea la operación.
La opción tiene valor falso por defecto y no habilita producción, Android o
Test Store en Release. Los derechos se siguen confirmando en Dev.

Distribuir esta configuración exclusivamente como TestFlight interno. Apple
permite utilizar una cuenta Sandbox en TestFlight para simular incidencias de
cobro y devoluciones. [Procedimiento de Apple](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testing-subscriptions-and-in-app-purchases-in-testflight).

**Entrega interna 129 · 21/12/2026:** `1.53.0+129`, revisión
`761d826494490fbdaad6a814ea6ed047faebb9a4`. Flutter 3.47.5, Xcode 27.0,
análisis limpio, 2.033 pruebas del deportista correctas (una omisión previa) y
verificación de la API nativa de StoreKit con el SDK de iOS. Se compila en una
copia aislada del Mac mini con Dev, Firebase y `APPLE_SANDBOX_DISTRIBUTION=true`.
El IPA pasa las comprobaciones de firma, versión, compilación, Salud, APNs,
actividades en directo, widget y ausencia de depuración. SHA-256:
`1453c770f2cc71a57357fc8f2bd5c76e44395d98376f51035f2d586278213ddb`.
Apple confirma `4f5da2a8-b71a-4af7-8831-f8b827ddd47f`, `VALID`, `INTERNAL_ONLY`,
`IN_BETA_TESTING` y pertenencia automática al grupo interno habitual tras
confirmar la misma declaración de cifrado de la 128. Instalación y aceptación
de compras, impagos y devoluciones en iPhone pendientes de Javier. Android no
se vuelve a distribuir para esta prueba específica de Apple.

**Entrega interna 130 · 21/12/2026:** `1.53.0+130`, revisión
`d659ca1582c4eb524d211bb8ac9fd5e9d3f61cbc`. Nuevo producto Apple de tarifa
especial y comprobación de suscripciones vigentes antes de un segundo cobro.
Archive de la copia aislada del Mac con Flutter 3.47.5 y configuración Dev /
Sandbox, exportado con firma de distribución Apple. IPA comprobada con firma
profunda, versión, compilación del widget, Salud, APNs, Live Activities, ausencia
de depuración y revisión e identificador nuevos presentes en la compilación AOT.
SHA-256: `6450d3ef314904138aed3624fb193eff711988aa2f0c5ec168de6ced75353507`.
Apple confirma la recepción de la subida interna a las 23:57:52 CET y
posteriormente `02c80d87-d6e9-403d-99ab-e0f65b852985` como `COMPLETE`,
`VALID`, `INTERNAL_ONLY` e `IN_BETA_TESTING`, con aviso automático y pertenencia
al grupo «Beta Testers EntrenaOp Interno». Se conserva la declaración de cifrado
no exento `false` de la 129 tras comprobar que no cambiaron criptografía ni
dependencias. Instalación y aceptación física pendientes de Javier.
La prueba específica es de iOS; Android no se vuelve a distribuir.

## Distribución interna con la API de App Store Connect · 19/12/2026

La 125 (`1.52.1`) se exportó firmada y se subió desde el Mac mini con una
clave de equipo de App Store Connect. Apple confirmó la recepción y el inicio
del procesamiento. El paquete exportado pasó la verificación de firma, versión,
compilación, revisión, servicios Dev y permisos de notificaciones y HealthKit.

La clave con rol Desarrollador permitió autenticarse, pero Apple denegó la
firma en la nube. Javier autorizó una clave con rol Administración e invalidar
la anterior. La nueva clave permitió exportar y subir la 125. Su alcance es el
del equipo de App Store Connect y se custodia exclusivamente en el Mac, en
`~/.appstoreconnect/private_keys/`, con permisos 600. El identificador de clave
y el emisor están en `~/.appstoreconnect/entrenaop-release.plist`, también con
permisos 600, bajo las claves `keyID` e `issuerID`. No se versionan estos archivos.
La clave de Desarrollador se revocó en Apple y se retiró su copia del Mac.
[Certificados gestionados por Apple](https://developer.apple.com/help/account/certificates/cloud-managed-certificates/).

Para exportar y subir un Archive con el método App Store Connect, utilizar
el helper con `--app-store-connect` y los argumentos habituales de Xcode:

```bash
python3 tools/xcodebuild_signing.py --app-store-connect -exportArchive \
  -archivePath "$ARCHIVE" -exportPath "$EXPORT_PATH" \
  -exportOptionsPlist "$EXPORT_OPTIONS"
```

Comprobar el IPA antes de subir y usar `testFlightInternalTestingOnly=true`
en las opciones de exportación y subida para las pruebas internas. La clave
autentica estas operaciones sin depender de la sesión de Apple ID de Xcode.
El Mac sigue siendo necesario para compilar iOS y la firma local durante el
Archive puede requerir el llavero desbloqueado. Para esa firma, utilizar el
modo con sesión gráfica que se describe a continuación.

## Firma de TestFlight con la sesión gráfica desbloqueada · 19/12/2026

El Mac mini tenía Xcode 27.0 y llevaba encendido desde las 10:04. La 124 se
subió correctamente a las 10:41. A las 11:30 se bloqueó la pantalla y a las
12:38, durante el Archive de la 125, Xcode informó `missing Xcode-Username` al
leer sus credenciales. En ese mismo intervalo, el registro de seguridad
contiene tres errores `-25308` de acceso al llavero bloqueado
([explicación de Apple](https://developer.apple.com/forums/thread/724013)).
La exportación posterior devolvió `No Accounts`. El registro de energía
confirma que el Mac permaneció encendido. Existe un
[informe del mismo fallo en Xcode 27](https://idvork.in/apple-bugs) con la
sesión bloqueada. Los registros del Mac son compatibles con ese problema.

Para un Archive firmado o una distribución que usa la cuenta de Xcode, ejecutar
`python3 tools/xcodebuild_signing.py` seguido de los argumentos que recibiría
`xcodebuild`. El helper comprueba la sesión de consola activa y desbloqueada
antes de iniciar Xcode. Mantiene activa la pantalla mediante `caffeinate`
durante esa ejecución y vuelve a comprobar el bloqueo antes de firmar. No
cambia los ajustes permanentes de reposo ni del llavero. Si la sesión está
bloqueada, el proceso termina con código 75. Un bloqueo manual durante la
firma sigue siendo posible.

Javier confirma que la cuenta sigue visible en la interfaz de Xcode. Una
exportación adicional con la sesión gráfica desbloqueada también falla con
`No Accounts`. El error acredita que el proceso de distribución no puede usar
las credenciales, aunque la interfaz muestre la cuenta. El reinicio de la
sesión ha permitido distribuir compilaciones anteriores, pero la protección
del bloqueo por sí sola no recupera las credenciales de un fallo previo.

El helper se utiliza desde la sesión gráfica del Mac, también si se inicia el
trabajo por SSH mediante `launchctl` en el dominio `gui`. El archivo de la 125
se conserva para reintentar la distribución sin repetir la compilación.

## Push en TestFlight interno

El 12/12/2026 se comprueba que Push Notifications y HealthKit están activados
en `com.entrenaOp.entrenaop`. Firebase `entrenaop-dev` tiene la app **EntrenaOP
iOS Dev** y acepta su clave APNs de distribución, limitada a ese identificador.
La clave privada queda fuera del repositorio y de la compilación.

En el Mac con Xcode 26.2 o posterior, descargar `GoogleService-Info.plist` de
esa app en Firebase y preparar la compilación `1.43.0+92` desde la raíz.

```bash
bash tools/prepare_iphone_dev.sh --push-plist "$HOME/Downloads/GoogleService-Info.plist"
python3 tools/xcodebuild_signing.py -workspace ios/Runner.xcworkspace -scheme Runner -configuration Release \
  -destination 'generic/platform=iOS' -archivePath build/ios/EntrenaOP-Push-Dev.xcarchive \
  -allowProvisioningUpdates \
  ENTRENAOP_RELEASE_ENTITLEMENTS=Runner/RunnerTestFlightPush.entitlements archive
```

Exportar primero la IPA con el método App Store Connect, utilizando el mismo
helper de firma en la exportación y en la subida. Comprobar en la IPA
firmada para distribución la versión `1.43.0 (92)`, el permiso
`aps-environment=production` y los permisos de Salud. El archivo local puede
tener la firma de desarrollo hasta que Xcode lo vuelva a firmar para
distribución. Subir con **TestFlight Internal Only**. La app mantiene Supabase y
Firebase Dev. Instalar en el iPhone de ensayo, conceder
el permiso desde **Preparador → Avisos del preparador** y comprobar que un
mensaje de una cuenta vinculada llega con la app en segundo plano y abre la
bandeja correcta. La IPA de la 92 se ha verificado. La instalación y la
recepción física quedan pendientes.

**Prueba local de contactos · 20/12/2026:** se confirma que el Mac tiene un
perfil de desarrollo vigente para el identificador de EntrenaOP con
`aps-environment=development`. Debug solicita ese permiso mediante
`RunnerDebugPush.entitlements` y conserva los dos permisos de Salud. Para
probar el transporte, compilar con los datos públicos del plist de Firebase
iOS Dev y el entorno de compras de prueba. La entrega TestFlight utiliza
su configuración de firma de distribución. La recepción física requiere
la instalación firmada y el permiso de avisos profesionales en el dispositivo.

La actividad de carrera y fuerza usa ActivityKit local con
`NSSupportsLiveActivities`. El GPS de la sesión en segundo plano se configura
con `UIBackgroundModes` y Core Location. Estas funciones ya están configuradas
en el proyecto. [ActivityKit](https://developer.apple.com/documentation/activitykit/displaying-live-data-with-live-activities) ·
[Ubicación en segundo plano](https://developer.apple.com/documentation/corelocation/handling-location-updates-in-the-background).

## TestFlight externo por invitación

Javier confirma el funcionamiento de la 126 (`1.52.2`) el 19/12/2026 y solicita
la distribución externa. Se prepara `1.52.2+127` con el código funcional de la
126 y los servicios Dev. Se aumenta únicamente la compilación, pues la 126
se distribuyó con `testFlightInternalTestingOnly=true`. La 127 se prepara con
esa opción a `false` para el grupo externo de prueba existente.

La compilación `1.51.2+116` utiliza el mismo código de la `1.51.2+115` interna,
incluida la edición de sesiones antes de pautar desde el móvil. Se prepara
con los servicios Dev y la opción de distribución externa activada para
añadirla al grupo de pruebas de TestFlight.

La compilación `1.39.2+88` prepara el mismo código de la beta `1.39.2+87`
para un grupo externo de TestFlight. Se incrementa el número de compilación y
se archiva Release con `APP_ENV=development`. En la exportación de App Store
Connect, `testFlightInternalTestingOnly` se fija a `false` y la numeración se
toma de `pubspec.yaml`.

La primera entrega externa requiere la revisión beta de Apple. En TestFlight,
añadir la compilación al grupo externo y completar los datos de revisión.
Tras la aprobación, invitar por correo a las personas elegidas.
[Pruebas externas en Apple](https://developer.apple.com/help/app-store-connect/test-a-beta-version/invite-external-testers/).

## TestFlight interno y Salud

El 11/12/2026 App Store Connect rechazó `1.39.1+86` porque faltaba
`NSHealthUpdateUsageDescription` en `Runner.app`. En `1.39.2+87` el texto
describe el acceso de solo lectura. El adaptador de HealthKit solicita permisos
con `toShare: []`. La validación del Archive debe comprobar ambas descripciones
de Salud en el `Info.plist` compilado antes de enviar Release Dev con la opción
**TestFlight Internal Only**.
[Configuración de HealthKit en Apple](https://developer.apple.com/documentation/xcode/configuring-healthkit-access).

## Distribución de pruebas · 03/11/2026

Javier descarta TestFlight para este recorrido. Se conserva el flujo de GitHub
Desktop sobre `main`, preparación y ejecución con Xcode en el iPhone. El Mac
encendido y controlable a distancia no basta para instalar: Xcode debe tener
acceso al dispositivo por cable o por una conexión de desarrollo configurada.
No se presenta la app web como sustituto de HealthKit/WorkoutKit. Las nuevas
aceptaciones Apple se aplazan hasta instalar la compilación correspondiente.

## Recuperar la firma del Mac mini · 03/11/2026

Xcode rechaza la instalación en Iphone-JVR con «The executable is ad-hoc
signed». La comprobación directa del Mac identifica la causa: su único
certificado Apple Development está revocado (`CSSMERR_TP_CERT_REVOKED`), y la
verificación del paquete falla por esa misma revocación. Limpiar la compilación
no renueva el certificado. No se acredita qué operación lo revocó.

Se crea una nueva identidad Apple Development desde Xcode → Settings → Apple
Accounts → equipo de Javier → Manage Certificates → +. Se conserva el
certificado del MacBook Air de Isabel y no se trasladan claves privadas entre
equipos. El esquema **Runner iPhone** vuelve a Run Release; se preservan los
otros ajustes locales de firma y las resoluciones SPM del Mac.

La firma por SSH falla con `errSecInternalComponent`. Se termina desde la
sesión interactiva de Xcode, autorizando el acceso de `codesign` al llavero en
el propio Mac. La preparación se repite sobre `80110ebd` con el entorno Dev
explícito; Xcode acredita **Build Succeeded**, versión **1.4.0+7**, y el snapshot
Dart contiene esa revisión. `codesign --verify --deep --strict` valida el
paquete completo; el perfil incluye Iphone-JVR. `devicectl` acredita su
instalación por reemplazo, sin desinstalar la app. Tras desbloquear el teléfono,
se acredita el arranque sin depurador y el proceso Runner activo después de
abrirlo. Esta comprobación no sustituye la aceptación visual ni los recorridos
funcionales de la versión.

## Probar Trainer y el chat actualizado · 27/10/2026

Las fuentes de `main` incluyen el refresco del chat del deportista cada 15
segundos, conservando borrador e historial cargado, con pausa en segundo plano.
Se verifica el adaptador móvil y el flujo de preparación; la compilación,
firma e instalación física quedan a cargo de Javier.

Después de Fetch/Pull en GitHub Desktop, desde la raíz del proyecto del Mac:

```sh
bash tools/prepare_iphone_dev.sh
```

En el workspace abierto, usar **Runner iPhone**, el iPhone físico y **Cmd+R**.
El script resuelve las dependencias bloqueadas y prepara Release con Dev y la
revisión Git. No basta con abrir un proyecto cuyo Generated.xcconfig todavía
identifique una preparación anterior. Perfil → Versión de la app permite
comprobar revisión y entorno del ejecutable instalado.

Prueba corta con tu cuenta vinculada o un alumno de ensayo:

1. Abrir Preparador → conversación del preparador elegido. Dejar texto sin
   enviar y contestar desde Trainer: la respuesta debe aparecer en unos 15
   segundos, conservando ese borrador.
2. Mandar una respuesta desde el iPhone: en Trainer deben actualizarse campana y
   globo del alumno en unos 30 segundos. Abrir el globo y comprobar la etapa y la
   desaparición del aviso tras cargar el mensaje.
3. Pasar la app a segundo plano y volver: se consulta la conversación al volver.
   Cambiar de preparador no debe mezclar sus mensajes.
4. Desde Trainer, asignar/mover/retirar una sesión pendiente y comprobar su estado
   en la agenda del deportista, sin alterar resultados anteriores.

Esto prueba el chat con la app abierta y su reanudación. Los push reales de iOS
siguen pendientes de Apple Developer/APNs; no se solicitan esos pagos ni se
acreditan notificaciones con la app cerrada en esta entrega.


## Instalar la versión actual con Garmin · 22/10/2026

En GitHub Desktop del Mac, seleccionar `main`, hacer **Fetch origin → Pull
origin** y abrir Terminal en la carpeta de EntrenaOP. Con el iPhone conectado:

```sh
bash tools/prepare_iphone_dev.sh
```

El comando resuelve el lockfile, prepara **Release con Supabase de desarrollo**
y los metadatos de revisión, y abre `ios/Runner.xcworkspace`. En Xcode elegir
**Runner iPhone**, seleccionar el iPhone físico y pulsar **▶︎ / Cmd+R**. La firma
automática existente utiliza el equipo de Javier; si aparece el aviso del
llavero, permitir el uso de la clave directamente en el Mac. El comando prepara
la configuración; Xcode compila, firma e instala. No acredita instalación hasta
que esa ejecución termine en el dispositivo.

No desinstalar la app anterior. Release permite abrirla después desde su icono
sin el Mac. Revisar Perfil → Versión de la app para distinguir el código
descargado del ejecutable instalado. El script fija `APP_ENV=development` y la
URL Dev y sustituye la configuración generada anterior; no lee archivos `.env`
ni incluye la clave de compras de prueba.

Para Garmin no se copian Client ID, Client Secret ni archivos locales: las
credenciales privadas permanecen en las funciones de Dev. En el iPhone:
**Perfil → Conexión con Garmin → Conectar Garmin**; autorizar en Safari, volver
a EntrenaOP y actualizar el estado si hace falta. **Enviar una carrera** abre
la cita y la revisión antes del envío. Después sincronizar Garmin Connect con
el fēnix 8. Crear la sesión en Garmin y verla en el reloj son comprobaciones
distintas. Javier confirma después la instalación en el iPhone y aporta vídeo
de recepción e inicio en fēnix 8; eso acredita este recorrido nominal, sin cerrar
la revisión de instrucciones, rangos y avisos durante una carrera completa.

`--no-open` prepara lo mismo sin abrir Xcode para automatización. La CI de
Garmin incluye ahora el preparador y una compilación iOS Release sin firma ni
publicación; no genera un instalador firmado ni sustituye la prueba física.
La [ejecución 39796122054](https://github.com/jchjdev/entrenaop/actions/runs/39796122054)
termina correctamente en backend, consumidor y compilación iOS Release sin firma
para `87f63de69a5f0fbeb804e347cc82cd663520cac6`.

## Herramientas y configuración

- Usar Flutter **3.47.5** con Dart **3.13.4**, la versión contrastada al
  trasladar el proyecto de Windows al Mac. `pubspec.lock` conserva las versiones
  de los paquetes; preparar el proyecto con `flutter pub get --enforce-lockfile`.
- Xcode debe estar seleccionado con `xcode-select`, tener completada su
  preparación inicial y disponer de la plataforma iOS requerida. Consultar
  `flutter doctor -v` y `xcodebuild -showdestinations -workspace
  ios/Runner.xcworkspace -scheme Runner` si no aparece ningún destino.
- La aplicación requiere **iOS 15 o posterior**, mínimo del SDK actual. El
  proyecto usa `UIScene` y registra los plugins al inicializar el motor implícito.
- Los plugins nativos actuales usan **Swift Package Manager**, integrado por
  Flutter en `Runner`. Los paquetes y frameworks generados dentro de
  `ios/Flutter/ephemeral/` no se versionan. No es necesario crear un Podfile.
  CocoaPods 1.16.2 queda disponible si un plugin futuro lo requiere.
- Mantener `FlutterDeepLinkingEnabled=false` y el esquema `es.entrenaop`:
  el SDK de Supabase recibe los callbacks mediante `app_links`, que admite
  `UIScene`. El callback configurado se define en `AuthRedirect`.

No hace falta configurar un equipo de firma para ejecutar en un simulador.
La instalación en dispositivos físicos requiere la firma descrita más abajo.

## Ejecutar con Supabase de desarrollo

Desde la raíz:

```sh
flutter pub get --enforce-lockfile
flutter devices
flutter run -d <identificador-del-simulador> --dart-define=APP_ENV=development
```

La configuración por defecto de `AppConfig` apunta a `entrenaop-dev`
(`sxbxfjqgoddzhtcyhalw`). No inyectar parámetros de producción para estas pruebas.
En VS Code, seleccionar el simulador y usar
`EntrenaOP App · dispositivo seleccionado`. El SDK elegido por VS Code debe
coincidir con el de la terminal (`flutter --version`).

Para compilar sin arrancar el simulador:

```sh
flutter build ios --simulator --debug --dart-define=APP_ENV=development
```

## Instalar en un iPhone físico

1. Conectar el iPhone al Mac, desbloquearlo y confiar en el ordenador. El modo
   desarrollador debe estar activado en Ajustes → Privacidad y seguridad.
2. Completar la licencia y preparación inicial de Xcode. Añadir la cuenta Apple
   en Xcode → Settings → Accounts.
3. Abrir `ios/Runner.xcworkspace`, seleccionar el target Runner y revisar
   Signing & Capabilities: firma automática y el equipo personal de Javier.
   El identificador de equipo del proyecto no es una credencial; los
   certificados, claves privadas y perfiles permanecen fuera del repositorio.
4. Preparar las dependencias con el lockfile y comprobar `flutter devices`.

Para instalar una versión que pueda abrirse desde el icono sin el depurador ni
el Mac conectado, usar release **con el entorno de desarrollo explícito**:

```sh
flutter pub get --enforce-lockfile
dart run tools/run_app.dart run --release -d <identificador-del-iphone> --dart-define=APP_ENV=development
```

Antes de probar funciones nuevas, comprobar Perfil → Versión de la app y copiar
la identificación si es necesario. La herramienta anterior añade revisión Git,
fecha UTC y estado de fuentes a la versión/build real del paquete instalado.
[Contrato y evidencia de compilación](APP_BUILD_IDENTITY.md). Actualizar Git o
publicar los portales web no reinstala la app en el iPhone.

Si aparece la pantalla negra que indica que las apps Flutter debug solo pueden
arrancar desde las herramientas, la app instalada sigue siendo debug. La
instalación permanece en el teléfono, pero hay que sustituirla por Release para
abrirla sin depurador. Lanzar después la configuración de compras debug vuelve
a sustituir la misma app: Git y la selección de modo no actualizan por sí solos
la versión instalada. Reinstalar con el mismo identificador conserva normalmente
los datos locales; no desinstalar para cambiar de modo. El acceso Pro se consulta
en Supabase también en Release; la compra Test Store solo se prueba en debug.

Para trasladar cambios de Windows al iPhone: guardar y subir a GitHub desde
Windows; en GitHub Desktop del Mac, usar Fetch origin y Pull origin; finalmente,
reinstalar en Release con `APP_ENV=development`. Si la subida de Windows se
rechaza porque el remoto tiene commits del Mac, integrar allí `origin/main`, conservar ambos trabajos y
subir sin force push. Un commit que solo existe en Windows todavía no se puede
descargar desde el Mac.

Si macOS solicita acceso de `codesign` al llavero, Javier introduce la contraseña
directamente en el Mac. Un rechazo de acceso a la clave puede producir
`errSecInternalComponent`; no copiar contraseñas al chat ni modificar los
controles del llavero para evitar el aviso. Para instalar desde Xcode se usa
el esquema compartido **Runner iPhone**, cuyo Run es Release sin depurador;
seleccionar Iphone-JVR y pulsar ⌘R. **Runner** conserva Debug para desarrollo
y pruebas de compras. Antes de compilar desde Xcode hay que preparar Flutter
con `APP_ENV=development` explícito, como en los comandos de esta guía:
el esquema elige el modo de compilación, no cambia los parámetros de entorno
que Flutter deja en `Generated.xcconfig`. No usar configuración de producción.

El equipo personal gratuito de Apple tiene perfiles de siete días: renovar la
instalación desde el Mac cuando caduque. No se necesita publicar en App Store
para esta prueba. Si el iPhone solicita confiar en el desarrollador, hacerlo
en Ajustes → General → VPN y gestión de dispositivos.

## Compras de prueba en iPhone · RevenueCat Test Store

Las compras de COM-013/014 se prueban en **móvil debug con Supabase Dev**.
La versión Release instalada para abrir desde el icono mantiene estas compras
deshabilitadas. Test Store de RevenueCat no equivale a App Store ni procesa
cobros reales; la integración Flutter requiere una compilación debug para esa
clave. [Restricciones oficiales de Test Store](https://www.revenuecat.com/docs/test-and-launch/sandbox/test-store).

Git transporta el código, `pubspec.lock` y la configuración de lanzamiento de
VS Code, pero `.gitignore` excluye `.env.*`. Hay que copiar también el archivo
local `.env.revenuecat-dev.json` de Windows a la raíz del proyecto del Mac.
Contiene `APP_ENV=development` y `REVENUECAT_TEST_API_KEY`, la clave pública
de SDK de Test Store; no debe contener claves privadas del proveedor ni la
clave de servicio de Supabase. No guardar el archivo real en Git.

Si la consola de Windows está conectada al Mac por SSH, usar `exit` o abrir
otra PowerShell **de Windows** antes de copiar. La ruta `E:\Dev\Flutter\...`
solo existe en Windows. En la configuración de Javier:

```powershell
scp "E:\Dev\Flutter\entrenaop\.env.revenuecat-dev.json" jvrmini@javiers-mac-mini.local:/Users/jvrmini/development/projects/entrenaop/.env.revenuecat-dev.json
```

Usar el mismo destino SSH que permite entrar en el Mac. Una conexión
Windows → Mac no permite al Mac leer automáticamente los archivos de Windows.
Conservar el punto inicial del nombre y la extensión `.json`, sin `.txt`.
Finder oculta los archivos con punto: `⌘⇧.` permite verlos.

Después de incorporar el código y copiar el archivo:

1. En el Mac, ejecutar `flutter pub get --enforce-lockfile` desde la raíz.
2. Seleccionar el **iPhone físico**, no el simulador, en la barra de VS Code.
3. Elegir **EntrenaOP Compras · móvil debug Dev** y pulsar F5.
4. Mantener el iPhone desbloqueado durante la instalación y aceptar, si aparece,
   el acceso a red local necesario para conectar el depurador de Flutter.
5. Abrir Perfil → Mi suscripción para comprobar el catálogo y acceso propio.
   Una cuenta con Pro gratuito puede ocultar la transición Free → compra.

La configuración de compras selecciona, **solo en macOS**, el arranque a través
de Xcode mediante `FLUTTER_LLDB_DEBUGGING=false`. Es una opción soportada por
Flutter 3.47.5; no cambia Windows, el modo debug ni la firma. El arranque directo
con LLDB se cerró antes de entrar en Flutter en la comprobación IOS-004.

Si aparece `Timed out waiting for CONFIGURATION_BUILD_DIR to update`, detener
la sesión, cerrar Xcode y volver a pulsar F5. Flutter lo abre de nuevo con la
configuración generada. Esta secuencia permitió completar el arranque comprobado;
no se fijan rutas de salida a mano en el proyecto ni se cambia a Release.
Si la pila de llamadas muestra un hilo detenido **en entry**, usar Continuar
para reanudarlo; comprobar también el hilo auxiliar `_compute` si aparece pausado.
Esto es distinto de una excepción de la aplicación, que debe investigarse.

La primera compilación resuelve y descarga el SDK nativo mediante Swift Package
Manager; puede tardar varios minutos. No crear un Podfile ni actualizar paquetes
para resolver una descarga pendiente. Detener y lanzar de nuevo incorpora el
plugin; hot reload por sí solo no lo registra. No cambiar a Release ni reutilizar
el procedimiento anterior de instalación sin depurador para probar Test Store.
[Contrato de compras y aceptación pendiente](PRO_LAUNCH.md).

## Verificación

El **08/10/2026** se comprobó en este Mac:

- Flutter 3.47.5/Dart 3.13.4, Xcode 26.2 (17C52) y CocoaPods 1.16.2.
- Instalación de componentes adicionales de Xcode con autorización
  administrativa e instalación del runtime iOS 26.3.1 (23D8133), seleccionado
  por `xcodebuild -downloadPlatform iOS`.
- Compilación y arranque en iPhone 17 Pro con `APP_ENV=development`:
  pantalla de acceso visible e inicialización de Supabase completada.
- Respuesta correcta de `/auth/v1/health` en Supabase de desarrollo.
- `flutter analyze` sin incidencias y **591 pruebas correctas**; una prueba
  exclusiva de web omitida en la ejecución nativa.
- Los `pubspec` y lockfiles de la app y del panel permanecen sin cambios.

La terminal y VS Code de este Mac apuntan al SDK nuevo instalado en una carpeta
separada. Se conserva el SDK antiguo y una copia de los ajustes anteriores.

Antes de cerrar cambios iOS, ejecutar `flutter analyze` y la batería de pruebas
de la raíz, además de compilar y comprobar el arranque en el simulador. En una
copia nueva, preparar también las dependencias de `admin_app/` con su lockfile:
el análisis desde la raíz incluye ese proyecto anidado.

El arranque no acredita por sí solo el login, un correo real de recuperación,
la reproducción de vídeo ni la selección de fotografías. Estos recorridos
requieren una comprobación funcional específica y no implican producción.

## Avisos del temporizador · UI-018

Javier comunica el 08/10/2026 una revisión superficial positiva en el simulador
de guardado, Evolución y fotos; no acredita todos los recorridos autenticados.
La recuperación por correo nativa puede esperar, sin requerir abrir un buzón
en el simulador.

UI-018 añade audioplayers 6.8.1 y WAV locales. El paquete Darwin 6.5.0 incluye
SPM con mínimo iOS 13, dentro del mínimo iOS 15 del proyecto. Esa revisión de
configuración no acredita la compilación ni la reproducción con el plugin nuevo.
Tras actualizar el repositorio, ejecutar pub get con lockfile, detener la app
y arrancarla de nuevo: hot reload no registra plugins nuevos. Comprobar
Sesión → Avisos del temporizador → Probar sonido, seguido de un intervalo de
40 segundos y descanso; registrar compilación, avisos y errores si los hubiera.
Existe un banco sin cuenta ni Supabase:

```sh
flutter run -d <simulador> -t tools/workout_cue_probe.dart
```

La configuración mezcla los pitidos con otro audio usando playback/mixWithOthers.
Volumen/silencio y convivencia con vídeo, música y auriculares necesitan prueba
nativa. No se habilita una garantía de avisos con pantalla bloqueada o app
suspendida. [Contrato y comprobaciones actuales](WORKOUT_AUDIO_2026_10_08.md).

## Comprobación posterior del audio · IOS-002 · 08/10/2026

Investigación coordinada con «Prepara EntrenaOP para iOS», autorizada por Javier.
La copia limpia del Mac y la app instalada seguían en `98e037e`; faltaban el
plugin de audio y los cinco WAV. Se revisó el diff de los dos commits nuevos,
avanzó hasta `774361b` y preparó las dependencias con lockfile. No se modificó
código ni se añadió otro commit en el Mac.

- Banco `tools/workout_cue_probe.dart` compilado y arrancado en iPhone 17 Pro,
  iOS 26.3.1, con audioplayers_darwin 6.5.0 registrado por SPM.
- Cinco WAV empaquetados e idénticos a los del repositorio. Reproducción de
  preparación, inicio, mitad, diez segundos, cuenta final 3/2/1, final y descanso.
- Javier confirma **«Sí, ahora suena»** al probarlo. Sin errores de audio.
- Análisis limpio y **621 pruebas correctas**, con una exclusiva web omitida.
- App principal relanzada con Supabase de desarrollo, árbol limpio en 774361b.
- Vibración activada, generadores hápticos nativos de Flutter y llamadas sin
  errores. Esto no acredita una vibración física en el simulador.

La causa comprobada fue la versión antigua ejecutada, no la configuración
playback/mixWithOthers. Mantener actualizados Git y el ejecutable: hot reload no
incorpora un plugin nuevo. La escucha y vibración en dispositivo real, volumen/
silencio, música, auriculares y una sesión de entrenamiento siguen pendientes.

## Instalación física · IOS-003 · 10/10/2026

Tras incorporar los cambios de Windows hasta `b590295`, se comprueba Xcode
27.0 (27A266a), licencia y preparación inicial completadas. Flutter detecta
el iPhone 12 de Javier con iOS 27.0.1, conectado por cable, emparejado y con
modo desarrollador activado. Javier inicia sesión en Apple y selecciona su
equipo personal; se comprueba un certificado Apple Development válido.

Xcode actualiza el formato del proyecto y conserva SPM. La firma automática
usa el equipo personal en Debug, Release y Profile. No se añaden paquetes ni
se cambian lockfiles, certificados o claves en Git. El esquema compartido
vuelve a Debug tras instalar la app en Release sin depurador y con
`APP_ENV=development`. Xcode acredita la ejecución en el iPhone y CoreDevice
lista EntrenaOP entre sus aplicaciones instaladas.

La primera compilación desde la herramienta de terminal falló al firmar por
`errSecInternalComponent`; la ejecución interactiva desde Xcode compiló,
firmó e instaló correctamente. No se modificaron los controles del llavero.
El análisis está limpio, las 742 pruebas de la raíz pasan con una exclusiva
web omitida y la compilación de desarrollo para simulador es correcta. La
misma versión arranca en el simulador iPhone 17 Pro/iOS 26.3.1; Device Hub
muestra Inicio, con la sesión de desarrollo ya conservada en ese dispositivo.

Javier comunica que **la vibración no funciona en el iPhone**. Queda como
incidencia física pendiente, sin atribuir todavía la causa a permisos ni
ajustes y sin acreditar el conjunto de avisos del temporizador. Los
«colapsos» que anuncia quedan pendientes de descripción o logs, sin
inventar reproducciones. El arranque no acredita login, recuperación por
correo, una sesión de gimnasio ni funcionamiento con auriculares o en
segundo plano. [Seguimiento de avisos](WORKOUT_AUDIO_2026_10_08.md).

## Corrección de vibración física · HAPT-002 · 10/10/2026

Se sustituye la ruta de efectos de interfaz iOS por pulsos finitos de Core
Haptics, sin paquetes ni permisos nuevos. Xcode instala la corrección en el
mismo iPhone 12 con Supabase de desarrollo. Javier confirma los dos pulsos
de «Probar vibración» y la consola registra el patrón de 420 ms sin error.
En una prueba posterior, Javier confirma también que la vibración y el
sonido se perciben sincronizados en el iPhone.
El análisis, las 744 pruebas Flutter (una exclusiva web omitida) y tres
pruebas nativas de los patrones pasan. El esquema vuelve a Debug tras la
instalación Release sin depurador. Quedan pendientes la sesión real con
todos sus hitos, auriculares y los «colapsos» todavía no descritos.
[Contrato, implementación y límites](WORKOUT_AUDIO_2026_10_08.md).

## Preparación de compras en el Mac · IOS-004 · 14/10/2026

El Mac está en `d5016de`, coincidente con GitHub al comenzar, con un archivo
de resolución SPM local previo conservado. Falta inicialmente el JSON de
compras y VS Code tiene seleccionado el simulador. Javier copia el archivo
desde Windows por SCP; se verifican sus dos campos, entorno development,
clave pública Test Store y exclusión de Git, sin mostrar su valor.

`flutter pub get --enforce-lockfile` prepara los paquetes resueltos, sin
actualizar `pubspec` ni lockfiles. El plugin purchases_flutter 10.15.2 usa
SPM con PurchasesHybridCommon 19.10.0 y RevenueCat iOS 5.94.0; su mínimo
iOS 13 queda dentro del mínimo iOS 15 del proyecto. El iPhone 12/iOS 27.0.1
está emparejado, conectado y con modo desarrollador habilitado. Se conserva
Flutter 3.47.5, Dart 3.13.4 y Xcode 27.0, así como el equipo y la firma existentes.

La primera compilación debug firma e instala, pero el lanzador LLDB directo
se cierra con SIGKILL en dyld antes de ejecutar Flutter. La firma local supera
la comprobación estricta y permite depuración. No se obtiene un informe Runner
que permita atribuir la causa del SIGKILL. La vía Xcode conecta en otro intento,
pero un arranque posterior agota la espera de CONFIGURATION_BUILD_DIR. Se
selecciona Xcode para esta configuración macOS y se reabre el IDE: F5 compila
en 15,9 s, conecta con el servicio de Dart y se acredita la inicialización de
Supabase Dev. Se reanudan los hilos detenidos en entry. Device Hub muestra
Inicio de la app actual en el iPhone físico, con la sesión conservada.
Javier confirma que Perfil → Mi suscripción muestra su acceso Pro existente.
Esto acredita la carga del panel, sin probar una nueva compra.

Análisis limpio, 45 pruebas Pro y 776 pruebas completas correctas, con la
omisión web existente. No se modifican código de la app, SDK, datos de cuentas,
compras ni producción. Los archivos locales de resolución de Swift Package
Manager se conservan separados del ajuste de lanzamiento/documentación.
Esta comprobación acredita preparación, compilación y arranque; la compra,
restauración y conciliación desde este iPhone quedan pendientes de aceptación.

## Uso desde el icono del iPhone · IOS-005 · 14/10/2026

Javier muestra la pantalla de Flutter que impide arrancar una app debug desde
el icono. Se instala Release con `APP_ENV=development`, sin incluir la clave de
Test Store. La configuración de compras debug se conserva.

La compilación por SSH encuentra `errSecInternalComponent` al firmar. La
compilación interactiva desde Xcode termina correctamente, instala y ejecuta
Release en el iPhone 12. Se cierra la ejecución de Xcode y CoreDevice vuelve a
abrir el mismo bundle sin LLDB: Device Hub muestra Inicio. Se verifica el
snapshot AOT y la firma estricta fuera del sandbox; la comprobación inicial
dentro del sandbox no podía leer la cadena del certificado. El esquema
compartido vuelve íntegramente a Debug, sin cambios de firma ni de llavero.

La comprobación adicional de F5 en Release compila en 99,7 s, pero queda en
«Installing and launching…»; se detiene la sesión y no se incorpora esa nueva
configuración como un flujo validado. Para esta instalación se acredita el
recorrido interactivo desde Xcode y el arranque posterior sin depurador.

El análisis está limpio y pasan las 45 pruebas de Pro, incluido el contrato
que deshabilita Test Store fuera de debug. No se cambian paquetes, derechos
de cuentas ni producción. La fuente instalada en esta comprobación es
`9aedb1f`: el cambio de contadores `00:00`, que Javier identifica como el
commit local de Windows `c6dd045`, todavía no está publicado en GitHub al
comprobarlo. Su incorporación y reinstalación quedan pendientes de esa subida.

## Integración de Windows y macOS · 14/10/2026

Javier autoriza integrar ambas líneas sin perder cambios. Windows conserva
`c6dd045` (entrada uniforme de tiempos) y `c1e97cb` (fotos y acción fija en la
vista de sesión); GitHub contiene `9aedb1f` y `a24ac6d`, procedentes del trabajo
de macOS. Los cuatro comparten la base `d5016de`. Se integran mediante merge
sin conflictos, conservando los cuatro commits y el ajuste macOS de arranque
de compras, sin sustituir el código de tiempos ni la vista de sesión.

La combinación pasa análisis en raíz, admin y `workout_editor_ui`, y sus
baterías completas: 791, 109 y nueve pruebas respectivamente. Las dos omisiones
web preexistentes se conservan. Se verifican las regresiones automatizadas de
tiempos y Pro, sin modificar compras, derechos de cuentas ni datos de servidor.
El archivo local previo `devtools_options.yaml` permanece sin incluir.

Después de la subida de esta integración, descargarla en el Mac mediante
Fetch origin y Pull origin. Si su copia tiene cambios locales o otra divergencia,
revisarlos e integrarlos antes de continuar, conservando ambos trabajos. Ejecutar
`flutter pub get --enforce-lockfile` y reinstalar para que el iPhone incorpore
los tiempos y las fotos. Release con `APP_ENV=development` permite abrir desde
el icono y consultar Pro; la configuración de compras móvil debug Dev permite
probar Test Store. Esta validación en Windows no acredita una reinstalación ni
una compra nueva en el iPhone. Free/Pro mantiene su aceptación física pendiente.

## Actualización del Mac y del iPhone · IOS-006 · 14/10/2026

Se contrasta GitHub y se actualiza `main` del Mac desde `a24ac6d` hasta
`d7d16aa` mediante fast-forward. Ya incorpora `c6dd045` (entrada `00:00`),
`c1e97cb` (fotos y acción fija) y los dos commits previos de macOS. Se conserva
sin cambios la configuración local previa de `project.pbxproj` y los dos
archivos de resolución de Swift Package Manager; no se incluyen en este punto
documental ni se sustituye trabajo ajeno.

En el Mac pasan los tres análisis y las baterías completas: 791 pruebas de
la app, 109 del admin y nueve del editor compartido, con las dos omisiones web
preexistentes. Se mantienen los lockfiles de las apps; el editor, que no versiona
su lockfile, prepara sus dependencias solo desde la caché existente.

La firma por SSH vuelve a fallar con `errSecInternalComponent`. Se prepara
temporalmente Runner en Release sin depurador, con `APP_ENV=development` y sin
clave Test Store, y Javier ejecuta desde Xcode y confirma que la app abre.
La nueva aplicación supera la verificación estricta de firma y contiene el
snapshot AOT; CoreDevice termina el proceso anterior y vuelve a abrir el bundle
sin LLDB. El esquema compartido vuelve íntegramente a su estado Debug previo.

El iPhone ya tiene el código integrado `d7d16aa`, en lugar de la instalación
anterior que no incluía los tiempos y las fotos. Se solicita comprobar la
entrada `130` → `01:30` y el panel de acceso Pro en el teléfono; esa comprobación
visual sigue pendiente de respuesta. Release consulta el acceso Pro de Supabase
Dev; una compra nueva o restauración de Test Store sigue requiriendo debug Dev
y no se acredita por esta instalación. No se modifican datos de cuentas,
compras ni producción.

## Corrección de agilidad y calculadora FAS · UI-031 · 14/10/2026

El código `1e6273e` corrige la entrada de agilidad de Tropa y FAS a segundos
decimales, reduce los números de la calculadora y cierra el teclado al volver.
Análisis limpio, 798 pruebas raíz correctas con la omisión web existente y
17 pruebas específicas correctas sobre el código final. Tres capturas de
widgets con fuentes reales revisadas en 390/320 px y texto al doble.

Xcode compiló Release de desarrollo a las 21:19 (hora local), con cero errores.
Se verificó la firma completa del paquete y el snapshot Dart AOT. El paquete
firmado se instaló por reemplazo con `devicectl` en Iphone-JVR y se relanzó
correctamente sin depurador. `Generated.xcconfig` conserva `APP_ENV=development`
sin clave de Test Store; Pro continúa consultándose en Supabase Dev y no se
habilitan compras Release. Los tres ajustes temporales del esquema se
restauraron a Debug, preservando los cambios locales anteriores del proyecto
y los lockfiles SPM. No se desinstaló la app ni se modificó producción.

Queda la confirmación física de escritura/corrección de agilidad, tamaño de los
campos y teclado cerrado al volver al menú; la instalación y el arranque sí
están comprobados. El detalle de la corrección está en `docs/VISUAL_DESIGN.md`.

Javier confirma que el funcionamiento corregido es correcto, pero aporta la
referencia de Android y rechaza cambiar la disposición. Se recuperan las
cuatro tarjetas en dos columnas en 390 px y las unidades dentro del campo,
ajustando el tamaño de la marca al espacio disponible. Se conserva el arreglo
de segundos decimales y teclado. Análisis limpio, 798 pruebas de raíz correctas
con la omisión web y tres capturas nuevas revisadas. Xcode recompila Release
Dev a las 21:27, con cero errores; firma y snapshot AOT verificados, instalación
y estado Running Runner on Iphone-JVR comprobados. Los ajustes temporales del
esquema vuelven a Debug. La aceptación visual de esta distribución final en el
iPhone sigue pendiente; no se confunde con la confirmación funcional anterior.

## Runner pausado y esquema estable de iPhone · IOS-007 · 14/10/2026

Tras la instalación anterior Javier comunica pantalla blanca y «Paused Runner
on Iphone-JVR». Xcode acredita otra ejecución Debug/JIT, detenida en
`NOTIFY_DEBUGGER_ABOUT_RX_PAGES`, breakpoint 1.1. No hay una excepción de la
calculadora en esa observación. El esquema Runner había vuelto a Debug tras
la instalación temporal Release: una ejecución posterior puede reemplazar
la app del teléfono con Debug.

Se detiene esa sesión y se reinstala por reemplazo la Release firmada del
código `3ac58e9`; `devicectl` la arranca sin depurador y Device Hub muestra
Inicio renderizado en el iPhone. Se añade **Runner iPhone**, esquema compartido
que conserva las acciones de construcción y usa Run Release/PosixSpawn sin
LLDB. Se selecciona en Xcode y se verifica con Run: compilación con cero
errores, instalación y estado Running. Flutter apunta a esta raíz y
`lib/main.dart`, con `APP_ENV=development`; el binario incluye el campo de la
cuadrícula final (`_buildMarkField`). Runner mantiene Debug y no se desactivan
los breakpoints internos necesarios para depurarlo. La comprobación del
arranque y del esquema es nativa.

Javier señala que FAS aún aparece sin cuadrícula. Device Hub muestra las
tarjetas y H/M apilados: el umbral anterior de texto 1,2 activa esa distribución
en su iPhone, aunque el binario ya incluye el campo final. Se mide la escala
sobre una fuente de 16 puntos y se conserva la cuadrícula por debajo de 1,6,
incluida ampliación moderada 1,3. La misma regla mantiene H/M horizontales.
Análisis limpio, 799 pruebas raíz correctas con la omisión web existente,
13 pruebas de calculadora y cuatro capturas de widgets revisadas. Xcode
compila e instala el ajuste en Release Dev con Runner iPhone a las 21:41;
firma y AOT correctos. No cambia datos, paquetes, baremos ni producción.

Device Hub muestra después la calculadora FAS en el iPhone físico con cuatro
tarjetas en dos columnas, H/M horizontales y valores completos de plancha y
carrera `05:50`, además de agilidad `12,05 s`. El teclado está cerrado en esa
observación. La distribución final está acreditada visualmente; la aceptación
estética de Javier y la repetición completa de guardar un test siguen siendo
comprobaciones distintas, no realizadas por el agente.

## Compacto instalado en Iphone-JVR · 19/10/2026

El Mac avanza mediante fast-forward desde `7cca2bc` hasta
`1ac37816c2749d71680e26a62d6531fafb8ccb96`, que incluye Compacto (`6e32099`).
Se revisan y conservan los cambios locales previos del proyecto, del esquema
Runner y las dos resoluciones SPM. Flutter 3.47.5 y Xcode 27.0 se mantienen;
las dependencias se preparan con `--enforce-lockfile`.

La compilación Release sin firma termina correctamente. Dos intentos de firma
desde SSH fallan con `errSecInternalComponent`, incluso después de desbloquear
el Mac. Se utiliza la sesión interactiva existente de Xcode, con el esquema
compartido **Runner iPhone** y destino **Iphone-JVR**, sin modificar el llavero
ni la firma del proyecto. Xcode produce el paquete Release firmado e instala
la actualización. Se comprueba:

- `APP_ENV=development` explícito en la configuración generada y ausencia de
  la clave Test Store. No se configura producción.
- Verificación estricta y completa de firma del paquete de Xcode, generado
  a las 14:42 del 19/10/2026. Huella SHA-256 de `App.framework/App`:
  `8884d9cc207d1b4d025fb050f84a55e430b0a6e8313c8ab67e70b5db2d9ffa20`.
- CoreDevice acredita `com.entrenaOp.entrenaop` instalado en el iPhone 12 de
  Javier. Se conserva el identificador de la aplicación y no se desinstala.
- [Captura nativa del editor](visual-audit/compacto-2026-10-19/iphone-editor-real.png),
  1170 × 2532 px: editor abierto en una superserie, Tiempo y Carga alineados,
  tiempo `00:30` completo y teclado cerrado en esa observación.

La instalación y esa captura no acreditan todos los recorridos del teclado ni
la ausencia de recortes en cada pantalla. Javier continúa la prueba física;
el [recorrido de aceptación](COMPACT_FORMS_2026_10_19.md) incluye texto ampliado,
toque exterior, desplazamiento, cambios de campo, RIR, series y formatos.
Las pruebas completas de Flutter de esta implementación están documentadas allí.
