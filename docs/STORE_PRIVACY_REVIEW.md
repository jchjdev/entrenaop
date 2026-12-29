# Privacidad para la distribución de EntrenaOP · 29/12/2026

Revisión de la app del deportista, módulos compartidos y borrador web.
Las fichas siguientes son una propuesta de trabajo. No se han enviado
declaraciones a las tiendas ni habilitado cobros. Revalidar con el binario
firmado, las opciones del servidor y los contratos vigentes en la entrega.

## Direcciones y diferencias

| Recurso | Comprobación | Antes de enviar |
|---|---|---|
| [Privacidad de la app](https://entrenaop.es/privacidad-app/) | HTTP 200 sin cuenta, guardada en Play. Se conserva /privacy/ para la web | Probar enlaces desde las aplicaciones firmadas |
| [Condiciones](https://entrenaop.es/terms/) | HTTP 404, igual que /legal/, /terms/subscriptions.html y /privacy/trainer.html | Publicar las páginas y probar enlaces en ficha y pantalla de compra |
| [Baja](https://entrenaop.es/baja/) | Instrucciones públicas y acceso a solicitud y consulta por referencia en Trainer. La versión 130 y el portal usan desarrollo. No se solicitó una baja en esta comprobación | Antes de producción verificar el proyecto y probar solicitud, referencia, consulta y baja sin reinstalar |
| Borrador web | Revisión local b1806b1. Ocho páginas y 181 referencias. La sección de baja explica el historial compartido, los archivos, Garmin y los 180 días del justificante | Contrastar identificación, conservación efectiva en producción y revisión jurídica. No distribuir el ZIP de pruebas |

Desde la raíz, configurar `TRAINER_PRODUCTION_PROJECT` y ejecutar
`python tools/build_website_launch.py --check-portal --portal-archive build/trainer-prod.zip`
conforme al [procedimiento del portal](PORTAL_RELEASE.md).
El resultado esperado hoy es un rechazo de Dev. La consulta contrasta
el entorno y los archivos publicados. La verificación funcional exige una cuenta
de prueba en el entorno de destino. Una respuesta 200 del servidor de la web
no prueba el funcionamiento de una ruta con fragmento.

## Propuesta para las dos consolas

En App Store Connect, tratar como vinculados al usuario los registros de
cuenta, compras y seguimiento asociados a su ID. La finalidad principal es
funcionalidad de la app. Valorar personalización para el plan adaptativo.
En Play Console, separar recogida de transferencia a terceros y distinguir
datos necesarios para la cuenta de funciones opcionales. Documentar la
excepción correspondiente antes de excluir el tratamiento por proveedores o
una comunicación iniciada por el usuario. No marcar automáticamente toda la
tabla como compartida ni afirmar que no se comparte nada.

| Flujo y destino | Apple · categorías a revisar | Google Play · categorías a revisar | Finalidad y comprobación |
|---|---|---|---|
| Cuenta y perfil en Supabase | Nombre, correo, ID de usuario, fotos y otros datos | Información personal, identificadores, fotos | Gestión de cuenta, seguridad, foto opcional y fecha de nacimiento para baremos. Revisar también el acceso de invitado |
| Entrenamientos, resultados, disponibilidad y marcas | Actividad física, salud si hay pulso o datos de salud | Actividad física y salud | Planificación, historial, métricas y personalización. Revisar campos libres y permisos del preparador |
| Salud de Apple, Watch y Garmin | Salud y actividad física | Actividad y salud para los flujos Android habilitados | Funciones opcionales. Comprobar lectura, envío de sesiones, recogida automática, revocación y separación entre importación y acceso del preparador |
| GPS de carrera del teléfono | Evaluar ubicación precisa solo si sale del dispositivo | Misma evaluación para ubicación precisa y aproximada | El canal nativo entrega puntos al cálculo local. En el recorrido revisado se sincronizan resultados y parciales. Comprobar tráfico, registros y SDK del binario final |
| Contactos, formularios, fotos y técnica | Mensajes, fotos o vídeos, otro contenido del usuario | Mensajes en la app, fotos, vídeos, archivos según adjuntos | Seguimiento y moderación. Supabase y Bunny. Probar bloqueo, denuncia, retirada y separación de historiales |
| Suscripciones, promociones y acreditación | Compras, ID de usuario y otros datos aplicables | Historial de compras, información personal | RevenueCat usa el ID de la cuenta. Distinguir estado de pago de datos de tarjeta. Stripe corresponde a la contratación web Trainer |
| Instalación y avisos | ID de dispositivo y otros tipos según SDK | ID de dispositivo u otros identificadores | Firebase Messaging y APNs. Probar inicio antes de autorizar, retirada, cierre y cambio de cuenta |
| Soporte y seguridad | Atención al cliente y diagnósticos si se envían | Mensajes, información de la app y rendimiento según envío | El usuario revisa el correo. Verificar por separado registros técnicos del servidor y SDK, finalidad y periodo |

No se identificó un uso publicitario de las métricas de salud. Revisar la
configuración y el tráfico de los SDK antes de responder sobre seguimiento,
analítica, cifrado en tránsito y datos opcionales. El GPS del teléfono y
las importaciones de proveedores requieren verificaciones independientes.

## Apple

Comprobación de App Store Connect del 29/12/2026. La 1.53.0 (130) figura
en pruebas internas de TestFlight. La ficha iOS 1.0 sigue en preparación,
sin compilación seleccionada. Revisar la versión comercial al preparar la
compilación de distribución. Se guardó la [ficha española](IOS_STORE_COPY.md)
con soporte, web y política de la app. Se completó la clasificación por edad
con contenido de usuarios, mensajería y salud y bienestar. Se aplicó la
[clasificación superior de Apple](https://developer.apple.com/help/app-store-connect/manage-app-information/set-an-app-age-rating)
de 18 años. Mantener la declaración en el alta. No adjuntar la 130 para
revisión porque carece de ese cambio.

Privacidad sin publicar. Tras recargar, los 15 tipos de datos del borrador
quedaron configurados como vinculados al usuario para funciones de la app,
sin seguimiento publicitario. Forma física y otros tipos de datos incluyen
también la finalidad de personalización del producto.
Antes de publicar, contrastar las finalidades, la vinculación a la cuenta
y el seguimiento con el tráfico de la compilación firmada y sus SDK.

- Exportar el informe de privacidad del archivo de distribución con Xcode.
  Verificar que incluye el manifiesto de device_health para UserDefaults
  (CA92.1, preferencias exclusivas de la app y asociación local de sesiones).
  Revisar además manifiestos, firmas y APIs de los SDK de terceros.
- Revisar en iPhone los mensajes del sistema para ubicación, fotos y Salud.
  El lector usa autorización de lectura. Comprobar el alcance de WorkoutKit
  por separado. Revisar permisos y capacidades reales de la entrega.
- Probar la baja desde Perfil, restauración, gestión y compra nativa, mostrar
  términos y privacidad en el recorrido comercial y comprobar la tarifa
  especial desde la gestión de Apple. Facilitar al revisor una cuenta de
  prueba operativa y explicar las funciones que dependen de hardware.

Fuentes de [privacidad de Apple](https://developer.apple.com/app-store/app-privacy-details/),
[manifiestos](https://developer.apple.com/documentation/bundleresources/privacy-manifest-files),
[motivos de acceso](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api),
[revisión](https://developer.apple.com/app-store/review/guidelines/),
[RevenueCat](https://www.revenuecat.com/docs/platform-resources/apple-platform-resources/apple-app-privacy)
y [Firebase para Apple](https://firebase.google.com/docs/ios/app-store-data-collection).

## Google Play

- Manifiesto combinado de release regenerado con Gradle el 29/12/2026.
  Objetivo API 36. Aparecen red, vibración, notificaciones, ubicación
  aproximada y precisa, servicios de primer plano, bloqueo de suspensión,
  mensajería y facturación. No aparecen ACCESS_BACKGROUND_LOCATION, AD_ID,
  permisos de Health Connect ni lectura masiva de archivos multimedia.
  Después de revisar el manifiesto se generó y subió la
  [candidata 130](GOOGLE_PLAY_CLOSED_TEST.md) sin distribuirla.
- Completar Seguridad de los datos. Salud se guardó como actividad
  física. No declarar acceso a Health Connect solo por aparecer como futuro
  en la web. Revisar las integraciones activas de la entrega.
- Justificar los servicios de primer plano de ubicación (carrera) y uso
  especial (temporizador). Preparar demostraciones de inicio voluntario,
  bloqueo de pantalla, notificación, parada y alternativa manual. Comprobar
  en el manifiesto combinado los permisos efectivos y volver a revisar el AAB.
- Probar el enlace web de baja sin app, la eliminación dentro de la app y la
  conservación limitada de registros de terceros. Verificar acceso para el
  revisor, público objetivo, clasificación, anuncios y moderación.

Fuentes de [datos de usuario](https://support.google.com/googleplay/android-developer/answer/10144311),
[seguridad de los datos](https://support.google.com/googleplay/android-developer/answer/10787469),
[salud](https://support.google.com/googleplay/android-developer/answer/14738291),
[servicios de primer plano](https://support.google.com/googleplay/android-developer/answer/13392821),
[baja](https://support.google.com/googleplay/android-developer/answer/13327111)
y [Firebase para Android](https://firebase.google.com/docs/android/play-data-disclosure).

## Visibilidad en las tiendas y calendario

- [Apple para comerciantes en la UE](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements)
  verifica y muestra dirección, teléfono y correo de contacto. Comprobar la
  categoría declarada y los datos que la ficha haría públicos antes de enviar.
- [Google Play para cuentas monetizadas](https://support.google.com/googleplay/android-developer/answer/13634081)
  muestra la dirección completa del perfil de pagos. La ausencia de datos
  en un borrador web no cambia este requisito de la ficha.
- La cuenta personal está documentada en [STORE_LAUNCH](STORE_LAUNCH.md)
  como posterior al 13 de noviembre de 2023. Para solicitar producción
  comprobar la [prueba cerrada de Play](https://support.google.com/googleplay/android-developer/answer/14151465)
  con al menos 12 probadores inscritos continuamente durante 14 días. No
  confundirla con las pruebas internas. Verificar el contador en la consola.

## Límites jurídicos y de operación

Mantener el borrador sin datos personales del titular. Antes de publicar
resolver la identificación del responsable y del prestador, las bases de
tratamiento por operación, la condición aplicable a datos de salud y su
retirada, la edad de los usuarios, los encargos, transferencias, plazos
de conservación, copias y evidencias de compra. El permiso del sistema
no acredita por sí solo todos esos extremos. Los textos de prueba ya
aceptados mantienen sus versiones. No sustituir retroactivamente los
documentos de Trainer por la revisión web.

[RGPD, artículos 6, 9, 13 y 28](https://www.boe.es/buscar/doc.php?id=DOUE-L-2016-80807)
y [LSSI, artículo 10](https://www.boe.es/buscar/act.php?id=BOE-A-2002-13758#a10).
