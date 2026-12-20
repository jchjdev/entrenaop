# Identificación de la app instalada · 22/10/2026

Javier no encuentra conversación/avisos y pide poder distinguir la versión
instalada de la que debe probar. La grabación muestra Perfil sin «Mi preparador»
ni «Carreras de Salud», accesos incondicionales presentes en main. Es compatible
con una compilación anterior; la grabación no permite recuperar su SHA exacto.
Publicar Trainer o ADMIN no actualiza la app instalada en el teléfono.

## Qué se muestra

Perfil → Ajustes → Versión de la app, encima de Cerrar sesión: versión y número reales del
paquete, entorno y revisión corta. Al abrir: revisión completa, modo, fecha UTC de
preparación y si había cambios locales. Copiar datos de versión copia únicamente
esa información técnica, sin usuario, correo, tokens, configuración o métricas.
En móvil no necesita red, no consulta otra cuenta y no añade permisos.

`package_info_plus: 10.2.2` lee versión/build reales y respeta las opciones de
Flutter `--build-name`/`--build-number`; no duplica la versión de pubspec en Dart.
La base sube a `1.0.0+2`. Requisitos contrastados con Flutter 3.47.5, Dart3.13,
AGP9.1/Gradle9.3.1/Kotlin2.4/Java17 e iOS15 existentes, sin elevar mínimos.
El lock añade solo el plugin y sus tres dependencias nuevas, sin actualizar las
versiones existentes. [Contrato oficial del plugin](https://pub.dev/packages/package_info_plus).

Si falla el plugin se muestra versión no disponible. Sin metadatos de fuente se
muestra revisión/fecha sin identificar. Nunca se deduce «última versión» de un
contador o SHA, ni se anuncia una actualización sin catálogo de distribución.
Este tramo no incorpora un servicio remoto de actualizaciones.

## Verificar una actualización en el móvil

### Flujo de pruebas y versiones · 19/12/2026

Javier acuerda agrupar las publicaciones móviles a partir de `1.52.2+126`.
Los cambios pequeños se guardan en Git y se prueban localmente con Xcode,
Android Studio o Flutter en los dispositivos de desarrollo accesibles y en el
simulador cuando proceda. La identidad de la revisión y la fecha de preparación
permiten distinguir iteraciones locales aunque compartan versión y compilación.

Cuando un conjunto de cambios esté comprobado, preparar una entrega en
TestFlight y Google Play internos. También se puede distribuir antes si una
prueba necesita específicamente las condiciones de la tienda, como la firma
de distribución o los avisos push, o si el dispositivo está fuera del alcance
de las instalaciones locales. Las pruebas externas se reservan para entregas
estables acordadas con Javier.

En `pubspec.yaml`, incrementar la versión visible por bloque funcional o de
correcciones. Las iteraciones internas de ese bloque pueden compartirla, por
ejemplo `1.52.3+127` y `1.52.3+128`. Cada nueva compilación de tienda utiliza un
número superior al publicado anteriormente. Los cambios cotidianos y las
pruebas locales pueden conservar los números de la última entrega e
identificarse por su revisión. Conservar el historial de TestFlight, cuyas
compilaciones dejan de estar disponibles para pruebas después de 90 días.
[TestFlight](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/).

### Comprobaciones de identidad

1. Para una entrega en tienda, comparar la línea `version:` de `pubspec.yaml`
   con la última publicación y guardar la versión y el número de compilación
   del bloque. En pruebas locales identificar además la revisión de Git.
2. Compilar la revisión acordada para la plataforma afectada en pruebas locales
   y para ambas plataformas en una entrega interna. En Android, comprobar el
   paquete, el código y el nombre de versión con `aapt dump badging`. En iOS,
   ejecutar `bash tools/prepare_iphone_dev.sh` antes de Run en Xcode. Tras
   actualizar Git, `ios/Flutter/Generated.xcconfig` puede conservar los números
   anteriores. Comprobar después `CFBundleShortVersionString` y `CFBundleVersion`
   de `Runner.app/Info.plist` en el Mac. Para las pruebas internas, confirmar
   también el entorno Dev.
3. Actualizar por reemplazo con una firma compatible para conservar la sesión
   y los borradores. Si la instalación local no admite reemplazo, utilizar el
   simulador, un dispositivo Dev compatible o una entrega interna cuando sea
   necesario. Leer la versión y la compilación instaladas en cada móvil con ADB, Xcode o
   **Perfil → Ajustes → Versión de la app**. Informar por separado del estado de
   Android e iOS e identificar la revisión de origen. Publicar el commit deja
   el código disponible para compilar en el otro equipo.

### Depuración física en iOS 27 · 20/12/2026

Con iOS 27.2.1, Xcode 27.0 y Flutter 3.47.5, el esquema Runner Debug
compiló con cero errores pero quedó pausado durante el arranque en
`NOTIFY_DEBUGGER_ABOUT_RX_PAGES`. El archivo de inicio de LLDB de Flutter
estaba configurado; el propio CLI de Flutter 3.47.5 incluye un recorrido de
continuación manual del punto de parada para iOS 27 y posteriores.

Se recuperó la prueba reutilizando la app Debug ya firmada por Xcode y
ejecutando desde la raíz, con Flutter 3.47.5 en PATH:

```bash
flutter run -d <UDID_DEL_IPHONE> --debug --no-pub \
  --use-application-binary="<RUTA_AL_RUNNER_APP_FIRMADO_POR_XCODE>"
```

Antes de lanzarla, detener la sesión previa de Runner desde Xcode. En el caso
comprobado se quedó bloqueado el proceso de depuración anterior; se identificó
y terminó específicamente su proceso en el dispositivo. El CLI reinstaló
por reemplazo `1.52.2+127`, revisión `8035c9b4`, arrancó Flutter, publicó el
servicio de depuración de Dart y confirmó la inicialización de Supabase Dev.
Mantener la sesión de Flutter abierta durante la prueba. Este recorrido no
requiere otra compilación firmada ni una publicación en TestFlight.

Al volver a pulsar Run en Xcode se reprodujo el bloqueo. Se comprobó que
puede mantenerse el depurador del CLI en una sesión local del Mac, incluso
tras cerrar la conexión remota, mediante `screen -dmS entrenaop-ios-debug`
seguido del comando anterior. El arranque volvió a completar la conexión
al servicio de Dart y la inicialización de Supabase. Mientras se prueba esa
instalación, usar la app en el iPhone y evitar iniciar otra sesión Run desde
Xcode; esta sustituye el proceso que está gestionando Flutter.

## Compilar o instalar con identidad

Desde la raíz, con Dart del SDK Flutter en PATH:

```sh
flutter pub get --enforce-lockfile
dart run tools/run_app.dart run --release -d ID_DEL_IPHONE --dart-define=APP_ENV=development
```

Para Android: `dart run tools/run_app.dart build apk --debug`.
`--dry-run` calcula la identidad sin ejecutar Flutter. La herramienta imprime
solo SHA/UTC/estado de fuentes, nunca los demás argumentos, que pueden contener
configuración. Rechaza sustituir las tres claves APP de identidad, también desde
un archivo de defines. Mantiene las demás opciones de Flutter.

El estado de fuentes cubre app, paquetes, assets, plataformas, pubspec/lock y
herramienta. Documentos, capturas y WIP de otros portales no etiquetan la app como
modificada. Un SHA con cambios locales no acredita igualdad con ese commit.
Cambiar defines o plugins exige una ejecución/compilación nueva; hot reload no
actualiza los datos nativos del paquete.

La CI existente de Salud utiliza el estampado al compilar la app principal iOS;
el laboratorio conserva su procedimiento. Para instalación física sigue vigente
[el recorrido principal](DEVICE_RUNNING_HISTORY.md#siguiente-prueba-con-el-iphone),
abriendo `ios/Runner.xcworkspace` desde la raíz, no el laboratorio. Esta entrega
no acredita instalación física ni publicación en tiendas.

## Verificación local

Análisis raíz limpio; diez pruebas focales correctas y batería completa raíz
con 1.251 correctas/una omisión previa. Tras colocar la tarjeta encima de Cerrar
sesión se repiten los cuatro casos de Perfil/diálogo y el análisis de las siete
fuentes/test/herramienta, limpios. La captura usa widgets reales a390px y texto
1,5, tema EntrenaOP y datos ficticios; no acredita instalación física.
[Diálogo](visual-audit/app-build-identity-2026-10-22/profile-version.png).
Se comprueban la versión nativa sobrescrita, metadatos desconocidos, copia solo
técnica, error seguro del lector y rechazo de sustitución del estampado desde
parámetros o JSON (ruta Windows incluida). Dry-run real correcto.
No se repiten baterías completas por la captura o el cambio de posición.

## Artefacto Android verificado

Fuente `661b279753d6121139a1933bccdc327e5c4ff0da`, preparada
`2026-10-22T02:23:04.679782Z`, `APP_SOURCE_DIRTY=false`. El comando real
`dart run tools/run_app.dart build apk --debug --no-pub --dart-define=APP_ENV=development`
compila correctamente. `aapt dump badging` contrasta bundle
`com.entrenaOp.entrenaop`, versionName1.0.0/versionCode2, mínimo24/target36;
los mínimos no se modifican.

APK local ignorado: `build/app/outputs/flutter-apk/app-debug.apk`,186.725.184bytes,
SHA-256 `9b66a2c43230e0b7aaa339b548bd7879afca1e98831e130fb768d83669283b73`.
No instalado ni distribuido por esta comprobación. La advertencia de herramientas
SDK XML3/4 no impide la compilación; no se actualiza el SDK como parte del cambio.
No se confunde un APK debug con una distribución iPhone.

## Compilación iOS verificada en CI

La [ejecución automática 39711352509](https://github.com/jchjdev/entrenaop/actions/runs/39711352509)
del commit `0c6244e577150cda7ec21f65b0b0c576bbc50b5f` termina correctamente.
Android `119603178009` e iOS `119603177841` pasan. El paso de la app principal iOS
registra ese SHA, preparación `2026-10-22T02:29:14.182759Z` y fuentes sin cambios;
a `02:32:25Z` confirma `build/ios/iphonesimulator/Runner.app` compilado.
Esto acredita compilación del plugin y estampado en la app principal para
simulador, sin firma ni publicación. La instalación física y su identificación
visible en el iPhone siguen pendientes. No se relanza CI ni se repiten pruebas
locales para registrar este resultado documental.
