# Pro: interfaz inicial y conexión de pagos

## Cierre de incidencias de pago · 21/12/2026

Se vuelven a ejecutar 79 pruebas de las funciones de RevenueCat y Stripe,
incluidas incidencias de cobro, recuperación y devolución. Pasan también los
contratos SQL de cambios de Trainer, Pro por plan y conciliación de RevenueCat
con ROLLBACK; este último parte de su configuración inicial deshabilitada
dentro de la transacción y se confirma SANDBOX al finalizar. La compra real de
prueba y los eventos de las tiendas siguen siendo comprobaciones distintas.

La beta interna 128 no permite iniciar compras. Para el ensayo remoto en iPhone
está disponible la compilación interna 129 con el modo Apple Sandbox explícito descrito en
[iOS](IOS_DEVELOPMENT.md#pruebas-nativas-de-compra-en-una-beta-interna).
Las pruebas de Flutter verifican que el SDK se bloquea sin una transacción de
aplicación Sandbox confirmada. La compra y devolución en dispositivo quedan
pendientes. Android todavía no está conectado al equipo de pruebas.

App Store Connect confirma el grupo `22728014`: mensual y anual ordinarias
en nivel 1, anual militar en nivel 2, sin compras promocionadas. Apple expone
las opciones de renovación del grupo en su hoja de gestión; se debe comprobar
la presentación y posibilidad de selección desde una cuenta sin acreditación
antes de aprobar la configuración comercial.
[Gestión de suscripciones de Apple](https://developer.apple.com/documentation/storekit/handling-subscriptions-billing).
Se habilita exclusivamente en Sandbox una gracia de tres días para renovaciones
de pago a pago, con `optIn=false` y `sandboxOptIn=true` releídos desde Apple.
La duración real de los ensayos depende de la velocidad de renovación Sandbox.

Recorrido pendiente de aceptación física en iPhone: usar la beta interna 129,
una cuenta EntrenaOP Free sin acreditación y una cuenta Sandbox de España sin
suscripción vigente. Rechazar la compra deshabilitando compras y renovaciones,
reactivar esa opción y comprar la mensualidad. Comprobar el listado de planes
en gestión de Apple, solicitar una devolución rechazada (`Other`, `DECLINE`)
y después una aprobada. En otra compra, deshabilitar renovaciones, observar la
gracia y rehabilitar la renovación para comprobar la recuperación.
[Incidencias](https://developer.apple.com/documentation/storekit/testing-failing-subscription-renewals-and-in-app-purchases),
[devoluciones](https://developer.apple.com/documentation/storekit/testing-refund-requests).

**Ensayo físico de iPhone · 21/12/2026, 23:15–23:20 (CET):** Javier confirma
el rechazo de la compra con renovaciones y compras deshabilitadas. Dev conserva
`free128` en Free y sin suscripción. Al reactivarlas, se registra
`INITIAL_PURCHASE` a las 22:14:56 UTC: mensualidad Apple Sandbox de 3,99 EUR,
con Pro efectivo. La hoja nativa «Planes disponibles» muestra la tarifa anual
militar de 34,95 EUR junto a la mensualidad y anualidad general, aun sin la
acreditación de EntrenaOP. Esta exposición del grupo bloquea la configuración
actual de oferta militar para ventas reales. No se contrató la opción militar.

Javier informa de un fallo al abrir la devolución nativa y de un funcionamiento
intermitente de «Gestionar o cancelar suscripción». No consta evento de devolución
en Dev; ambos recorridos requieren nueva comprobación. Finalmente pudo gestionar
y cancelar la mensualidad. Se recibe `CANCELLATION` a las 22:18:58 UTC, se conserva
Pro hasta las 22:19:51 UTC y se comprueba Free con `EXPIRATION` a las 22:19:55 UTC.
Quedan recuperación de cobro y devolución nativa.

**Aislamiento de la tarifa especial en Apple · 21/12/2026:** Javier aprueba
un grupo independiente. App Store Connect confirma el grupo `22737199` y el
producto `6850413487` (`entrenaop_pro_military_annual_apple`), anual renovable,
localizado como EntrenaOP Pro especial anual. Se configura España y el punto
de precio de 34,95 EUR, comprobado mediante su relación con el nuevo producto.
Google conserva su producto y plan actuales. Se mantiene la conciliación de
recibos anteriores y se comprueba que el identificador nuevo solo se admite
desde Apple. La aplicación consulta las suscripciones activas de StoreKit
antes de abrir otra compra, incluso si se ha cambiado de cuenta EntrenaOP.
La compra de la tarifa especial conserva la comprobación de acreditación.

Desplegada en Dev la migración `20261221222527` y las funciones de conciliación
`revenuecat-sync` y `revenuecat-webhook` (versión 23). Pasa el contrato SQL
militar con ROLLBACK, 27 pruebas de conciliación, 2.034 del deportista y 423 de
Admin, además de los dos análisis Flutter. La [beta interna de iOS 130](IOS_DEVELOPMENT.md#pruebas-nativas-de-compra-en-una-beta-interna)
queda disponible con la nueva suscripción para la aceptación física.

RevenueCat confirma el nuevo producto `prod2975690169` asociado al derecho
`pro` y al paquete `$rc_annual` de la oferta `military`. Se comprueba que en el
mismo paquete sigue asociado el producto Google `entrenaop_pro_military_annual:annual`.
La credencial de compras de Apple figura como válida. La importación automática
del catálogo desde App Store Connect requiere una credencial adicional que no
está configurada; se introdujo el identificador de producto manualmente.
App Store Connect devuelve HTTP 200 al retirar España del producto anterior
`6849808387` (estado `MISSING_METADATA`) y se verifica lista de territorios vacía;
el nuevo producto permanece disponible en España. Se conserva el producto
anterior y su reconocimiento en RevenueCat para los recibos históricos.
Pendiente comprobar físicamente el listado ordinario, la compra y renovación
especial, la prevención de doble contratación y la resuscripción desde el historial.
La configuración comercial permanece cerrada hasta esta aceptación.

**Ensayo del 22/12/2026:** Javier informa que, al gestionar los planes desde
TestFlight con la cuenta Apple habitual, sigue apareciendo el producto antiguo
«EntrenaOP Pro militar anual». La revisión de App Store Connect confirma que
el grupo general conserva ese identificador sin territorios disponibles tanto
en la disponibilidad general como en el plan anual; el grupo especial contiene
únicamente el producto nuevo disponible en España. La cuenta EntrenaOP de
prueba `free128` sigue sin acreditación y registra una mensualidad Apple
Sandbox vigente hasta el 23/12/2026 06:08:28 UTC. El periodo de 24 horas coincide
con el ritmo estándar de TestFlight usando la cuenta Apple habitual. Queda
repetir el listado con la cuenta Sandbox dedicada y comprobar si la opción
antigua admite realmente una contratación. La captura no acredita esa compra.
[Pruebas de suscripciones en TestFlight](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testing-subscriptions-and-in-app-purchases-in-testflight).

**Repetición con Sandbox dedicado · 22/12/2026:** se crea y verifica por Auth
una cuenta `free130` sin acreditación ni compras anteriores. Con `jchj.dev`
como cuenta Sandbox, se registra una mensualidad Apple Sandbox efectiva en
la cuenta Free y Javier confirma que el producto militar sigue apareciendo en
la hoja de planes. Por tanto, la cuenta Apple habitual no explica por sí sola
la exposición. El producto retirado solo tiene estado histórico Sandbox en
Dev, sin periodos vigentes. Se mantiene abierta la aceptación del aislamiento.

**Retirada definitiva en Apple · 22/12/2026:** Javier autoriza eliminar el
producto `6849808387` tras comprobar que carece de disponibilidad territorial,
figura en `MISSING_METADATA` y no tiene compras vigentes ni de producción en Dev.
Apple responde HTTP 204. La relectura del grupo general `22728014` devuelve
exclusivamente `entrenaop_pro_monthly` y `entrenaop_pro_annual`. El grupo especial
`22737199` contiene únicamente `entrenaop_pro_military_annual_apple`, con España
disponible. La consulta de los precios españoles confirma 3,99 EUR mensual,
39,99 EUR anual general y 34,95 EUR anual especial. No se altera RevenueCat,
Google Play ni el reconocimiento de recibos
históricos. Apple documenta que la propagación de metadatos a Sandbox puede
tardar hasta una hora. Queda repetir el listado nativo y la compra especial
desde la 130 interna, sin compilar otra entrega por este ajuste de catálogo.
[API de eliminación de una suscripción](https://developer.apple.com/documentation/appstoreconnectapi/delete-v1-subscriptions-_id_).

**Cambio nativo durante propagación · 22/12/2026, 09:35–09:39 CET:** la hoja
Sandbox todavía ofrece el producto eliminado a `free130`, cuenta sin acreditación.
Apple acepta programar el cambio, RevenueCat registra `PRODUCT_CHANGE` a las
08:35:05 UTC y `RENEWAL` a las 08:39:05 UTC con el identificador antiguo
`entrenaop_pro_military_annual`, 34,95 EUR. En el mismo instante registra
`CANCELLATION` de esa anualidad. Dev conserva la compra Sandbox como vigente
hasta 09:39:37 UTC, con acreditación militar falsa; la ficha RevenueCat muestra
la renovación desactivada. La prueba se realiza menos de una hora después
de la eliminación y no acredita que el nuevo catálogo esté propagado a Sandbox.
La ficha de RevenueCat también acredita una transferencia previa de recibos de
`free128` a `free130`, por lo que cambiar solo la cuenta EntrenaOP no garantiza
un historial Apple limpio. Se requiere repetir sin historial previo del tester,
tras el plazo de propagación, antes de dar por cerrada la exposición. Se prepara
`free131` en Dev, con acceso Free confirmado y sin compras ni acreditación.
Javier comunica inmediatamente después que la hoja de gestión sigue mostrando
la mensualidad de 3,99 EUR. Se ejecuta `revenuecat-sync` por el recorrido normal
de la cuenta `free130`; el proveedor devuelve derecho Pro activo asociado al
identificador antiguo por 34,95 EUR hasta 09:39:37 UTC. Queda documentada la
discrepancia entre el estado mostrado en el iPhone y la conciliación de
RevenueCat; no se acredita un cambio de modalidad consistente en ambas partes.

**Reinicio del Sandbox dedicado · 22/12/2026:** transcurrido el plazo de
propagación, Javier vuelve a detectar el producto retirado y autoriza limpiar
el historial de `jchj.dev`. Apple acepta la solicitud exclusiva para ese tester
con HTTP 201 (`4d7c14d8-4ce5-48bc-9fc2-8aeb825f9be1`). Se verifica que
`free131` continúa sin compras ni acreditación en Dev. Para eliminar también
la caché del dispositivo, Javier debe cerrar y volver a iniciar la sesión
Sandbox, confirmar el historial vacío y repetir la compra mensual y el listado
de planes de Apple con la 130 interna.
[Limpieza del historial Sandbox](https://developer.apple.com/documentation/storekit/testing-in-app-purchases-with-sandbox#Clear-the-purchase-history-for-a-Sandbox-Apple-Account).

**Repetición del 22/12/2026, 13:37 CET:** RevenueCat recibe `INITIAL_PURCHASE`
para la nueva mensualidad de la cuenta anterior `free130`. Javier confirma
que el listado sigue mostrando la tarifa histórica, varias horas después de
la eliminación. Apple sigue respondiendo HTTP 404 para el producto retirado y
el grupo general contiene exclusivamente los dos identificadores ordinarios.
Se repite la limpieza del mismo tester Sandbox, con respuesta HTTP 201
(`630e1496-75aa-4c83-bf41-3f0c090a0fe1`), para ejecutar el recorrido con la
cuenta EntrenaOP nueva `free131`, todavía sin compras. Si se reproduce en esa
combinación, procede informar del defecto de catálogo Sandbox a soporte de Apple.

**Comprobación del 23/12/2026:** se confirma el ciclo de mensualidad Sandbox de
`free131` (`INITIAL_PURCHASE` el 22/12 a las 22:51:55 UTC, cancelación y caducidad
a las 23:52:10 UTC). También se registra una transferencia en el instante
inicial, por lo que la trazabilidad de la cuenta previa no se puede descartar.
Javier sigue viendo la modalidad antigua el 23/12. Apple confirma ese día HTTP
404 para `6849808387`, únicamente mensual y anual en el grupo general y el
producto nuevo en el grupo especial. La incidencia persiste más de un día
después de la eliminación, con dos solicitudes aceptadas de limpieza Sandbox.
El siguiente paso es contrastar el catálogo en App Store Connect y trasladar
la discrepancia a soporte Apple, conservando las compras reales desactivadas.

**Incidencia Apple Developer · 23/12/2026:** Javier autoriza elevar el defecto
de catálogo. En Soporte de Apple Developer → Distribución → Compras dentro de
la app y suscripciones se envía por correo electrónico la descripción con
el identificador retirado, los grupos, la respuesta HTTP 404, los dos reinicios
Sandbox y la secuencia de cambio, renovación y cancelación registrada.
Apple confirma la recepción y asigna el caso **103052093545**. Pendiente
respuesta por correo electrónico. Se conserva el aislamiento actual hasta que
se pueda explicar y verificar el comportamiento de StoreKit.

Comprobación del 29/12/2026. El grupo 22728014 contiene mensual y anual.
El 22737199 contiene únicamente `entrenaop_pro_military_annual_apple`,
localizado como «EntrenaOP Pro especial anual». La opción «EntrenaOP Pro
militar anual» de la captura corresponde al nombre anterior. Desde 7881c20a
en iOS 17 o posterior se abre el grupo de las suscripciones vigentes verificadas
si es inequívoco. Si faltan datos, hay dos grupos o falla la presentación,
se mantiene la gestión general. Esto no controla la lista que Apple muestra
desde Ajustes. Comparar ambos accesos con una cuenta de prueba de Apple sin
historial anterior y una suscripción mensual ordinaria antes de cerrar el caso.

En Dev el 29/12 a las 14:11 UTC se observó en Apple Sandbox el producto
antiguo entrenaop_pro_military_annual con acceso Pro vigente a las 14:59 UTC
para una cuenta sin solicitud de tarifa militar. A las 15:10 UTC el mismo
producto extendió la vigencia de las 15:11 a las 16:11 UTC. No confundir con el nuevo
identificador terminado en _apple. Adjuntar el resultado al seguimiento del
caso antes de habilitar la oferta. Para la misma ficha no se recrea el catálogo
al pasar a producción. Las transacciones de prueba no son cobros reales.

El 29/12 se comprobó el hilo de soporte y los mensajes posteriores de Apple.
Solo se encontró el acuse del 23/12. App Store Connect mantiene dos productos
en 22728014 y uno en 22737199. A las 16:09 UTC seguía vigente el acceso de
prueba del identificador retirado. Al vencer a las 16:11:33 UTC se comprobó
que has_pro_access pasó de verdadero (16:11:32) a falso (16:11:38).
Esto comprueba el corte del acceso, sin presuponer qué opciones mostrará
la tienda después. No se modificaron productos ni recibos.

### Seguimiento enviado a Apple · 29/12/2026

Apple Developer confirmó la recepción en el caso **103052093545**.
Se facilitaron la cuenta de prueba, los pasos para reproducir el cambio
y la renovación observada. Sigue pendiente la respuesta técnica.
Se conserva el texto de referencia sin datos de la cuenta.

Hola, equipo de Apple:

Tenemos un dato nuevo para el caso 103052093545 de EntrenaOp (Apple ID
6846039583). El 29 de diciembre de 2026 comprobamos que, al cambiar de plan
desde la gestión de suscripciones de Apple en Sandbox, se seguía ofreciendo
«EntrenaOP Pro militar anual» por 34,95 €. Nuestro servidor recibió el
producto retirado entrenaop_pro_military_annual. A las 15:10 UTC registramos
una ampliación de su vigencia de las 15:11 a las 16:11 UTC.

En App Store Connect el grupo 22728014 solo muestra entrenaop_pro_monthly
y entrenaop_pro_annual. El producto vigente entrenaop_pro_military_annual_apple
pertenece al grupo separado 22737199. La prueba se hizo con una cuenta sin
acreditación para la tarifa especial.

¿Podéis verificar por qué se sigue ofreciendo el identificador retirado,
si está limitado a Sandbox y cómo evitar ese cambio de plan antes de publicar?
Gracias.

## Pro incluido en Trainer · 21/12/2026

En Dev, la suscripción profesional pagada puede incluir Pro personal del
preparador (Profesional/Completo) o de sus alumnos activos (Completo).
Las cuotas y el acceso al algoritmo personal consultan las mismas fuentes del
servidor. La pantalla Mi suscripción muestra la cobertura incluida y conserva
los datos de una compra de tienda simultánea. Una compra personal iniciada debe
confirmar su propia suscripción y no se considera validada por el Pro incluido
o un regalo independiente. Terminar el vínculo, cambiar de nivel o caducar la
cobertura profesional no retira una compra personal vigente.
[Contrato de Trainer](TRAINER_COMMERCIAL_CONTRACT.md#pro-incluido-y-cupo-de-los-tres-planes--21122026).

**19/12/2026 · preparación comercial:** la comprobación de las tiendas y del
código confirma que Pro mantiene Test Store para desarrollo y el acceso de
prueba, mientras que los cobros nativos de Apple y Google siguen pendientes.
Javier comunica que ha presentado la información bancaria/fiscal de Apple y
configurado la cuenta de comercio de Play, con su verificación bancaria
pendiente. Se conectan las apps iOS y Android de EntrenaOP al proyecto
RevenueCat existente y se verifican ambas credenciales. RevenueCat recibe además
la notificación de prueba de Google Play mediante el proyecto dedicado
`entrenaop-billing`, con permisos acotados. En la segunda revisión, Apple
muestra activos el acuerdo de apps de pago, el banco y los formularios fiscales.
Se crean los cuatro productos nativos con los precios de COM-021, se vinculan
en RevenueCat y se despliega la conciliación de ambas apps en Dev.
Los planes de Apple quedan en preparación para el envío. Para probar Google Play,
se activan los dos planes básicos en España y se habilita una lista de licencia
específica para el usuario de prueba de Javier. Play confirma que EntrenaOP aún
no dispone de acceso al canal de producción. Las compilaciones distribuidas
deshabilitan las compras y la compra local se limita al móvil de prueba.
Tras la autenticación de Javier en RevenueCat, se guarda el endpoint
de notificaciones de App Store en los dos campos de App Store Connect (Sandbox
y producción) y se comprueba que coinciden con la URL específica de EntrenaOP.
El webhook de RevenueCat hacia Supabase Dev mantiene su filtro Sandbox.
RevenueCat todavía no muestra notificaciones recibidas desde Apple. Pendientes:
verificación bancaria de Play y prueba de compra, restauración, renovación y
caducidad en los dispositivos físicos, incluida la recepción desde Apple. El
[estado de salida](STORE_LAUNCH.md#estado-comercial-y-web--19122026) recoge
los trámites del titular y el bloque técnico de integración con RevenueCat.

| Modalidad | Apple / Test Store | Google Play | Precio en España |
| --- | --- | --- | --- |
| Mensual | `entrenaop_pro_monthly` | `entrenaop_pro_monthly:monthly` | 3,99 € |
| Anual | `entrenaop_pro_annual` | `entrenaop_pro_annual:annual` | 39,99 € |

El grupo de Apple `EntrenaOP Pro` (22728014) reúne las dos suscripciones en
el nivel 1. En RevenueCat, los seis productos están en el derecho `pro` y los
paquetes `$rc_monthly` y `$rc_annual` de `default` (dos por plataforma).
Las modalidades nativas se preparan en España y se conserva la localización
de precios de la tienda. El webhook de Dev envía los eventos Sandbox del proyecto;
el servidor solo admite las tres apps configuradas. Se confirma HTTP 200 para
el evento TEST de RevenueCat y HTTP 401 para una petición sin autorización.
La respuesta canónica de Google se valida por producto y plan básico.
En la comprobación local pasan 1.997 pruebas de Flutter (una omitida), 21 de
las funciones de conciliación y el análisis Dart. Compila la APK debug con la
configuración nativa de Google, versión 1.52.2 (127), sin publicar otra entrega.
ADB no detecta dispositivos y el acceso al Mac mini no responde. No se han
realizado transacciones nativas en dispositivos durante esta revisión.

## Revisión del inicio adaptativo sin Pro · 02/11/2026

**Criterio elegido y aplicado en Dev:** Javier confirma conservar consulta e
historial y bloquear nuevos inicios adaptativos sin Pro efectivo vigente.
Las ejecuciones ya abiertas pueden continuar y finalizar. Activación, cálculo,
publicación y adaptación mantienen sus guardas anteriores. Se conserva la
separación entre permisos del preparador, programas editoriales y recursos Free.

Javier aporta una grabación de 79,96 segundos: jcharjim consulta su preparación
con la tarjeta «Pausada», entra en semanas de octubre y comienza tanto Carrera
fácil como Entrenamiento combinado. Reabre el criterio comercial y propone
valorar un cierre completo del programa al perder Pro.

**Diagnóstico previo al arreglo, comprobado mediante vídeo, código y Dev:**

- La cuenta tiene acceso Pro efectivo falso según `has_pro_access`, además de
  perfil Free. Existe una concesión manual de desarrollo anterior retirada;
  no se trata de confundir el campo `role` con una compra vigente.
- Conserva dos sesiones `algorithm/planned` con plantillas privadas propias de
  origen `algorithm`. Su estado deportivo sigue `training/auto_advance=true`.
- `refresh_adaptive_programs` proyecta una pausa comercial en la respuesta para
  Free sin modificar ese estado. La consulta de preparación lee el estado
  deportivo original y por eso puede describir el plan como en marcha.
- `advance_adaptive_program` no genera al faltar Pro; activación, cálculo y
  publicación tienen sus guardas. El vídeo acredita uso de entrenamiento ya
  pautado, no generación nueva ni acceso a los datos de otra persona.
- `start_reviewed_scheduled_workout` valida dueño, estado y versión y delega en
  `trainer_private.start_scheduled_workout`; éste no exige Pro para `algorithm`.
  El inicio directo por plantilla también acepta origen `algorithm` propio sin
  comprobar Pro. Por tanto, corregir sólo el botón o una única ruta no cierra
  el acceso. `authenticated` no tiene INSERT directo en `workout_executions` en
  el proyecto Dev contrastado.

La nueva consulta ha hecho accesible este camino y la validación del reparto
no cubrió suficientemente el inicio tras perder Pro. Los ensayos anteriores de
caducidad comprobaban conservación de estado, parada de generación y cuotas;
eso no acredita bloqueo de nuevos inicios de pautas conservadas.

La opción elegida mantiene consulta del plan, pautas conservadas y resultados
como lectura; exige Pro efectivo vigente para empezar otra sesión del algoritmo,
generar, revisar o adaptar y permite continuar y cerrar una ejecución ya iniciada.
Javier descarta cerrar la consulta. No se borran ni cancelan pautas para simular
el bloqueo comercial, ni se cambia la pausa voluntaria o la intención automática.

La corrección debe distinguir bloqueo comercial de pausa voluntaria y mostrar
el mismo acceso efectivo en Inicio, Entrenar, consulta y agenda. El servidor
debe comprobar todos los inicios, incluidos el acceso directo a la plantilla y
las rutas de dispositivos; no basta ocultar Comenzar. Se mantienen separados
las sesiones propias/oficiales Free, la cuota de Programas y lo pautado por un
preparador. Cancelar una renovación conserva Pro hasta su vencimiento efectivo.
La futura verificación necesita Pro vigente, retirada/caducidad, sesión antigua
pendiente, ejecución ya abierta, recuperación de Pro y entradas alternativas.

### Implementación y comprobación del 02/11

`20261102103402_adaptive_session_start_requires_pro.sql` incorpora la guarda al
único núcleo que inserta ejecuciones, después de comprobar acceso y recuperar
una ejecución propia abierta. No introduce una función alternativa sin guarda.
La vista previa añade `pro_required` fuera del hash de prescripción: retirar Pro
impide el inicio sin falsear un cambio de receta. La consulta de preparación y
su resumen exponen el mismo metadato; el estado deportivo guardado se conserva.
El cliente bloquea Comenzar, ofrece Ver Pro y actualiza el acceso al volver;
una retirada entre lectura e inicio transforma la vista en consulta sin reintento.
Inicio, Entrenar, plan y calendario distinguen el bloqueo comercial de la pausa.

Tras la prueba de Javier se suaviza la presentación: «Tu plan guardado» en la
consulta del plan, «Guardado» con marcador en Entrenar y «Activa Pro para entrenar con
este plan» junto a Ver Pro en la vista previa. Se retira «Pro inactivo · Solo
consulta»; los derechos y las acciones son los mismos. Las semanas y sesiones
guardadas mantienen nombres deportivos, sin tratar toda la preparación como
un aviso de acceso.
Esta revisión de textos e iconos pasa `flutter analyze` y las 43 pruebas focales
de Inicio, consulta del plan y vista previa, incluidas pantallas pequeñas y texto 2×.
En la siguiente revisión, un día vacío en Inicio muestra su resumen de agenda;
el plan guardado se consulta desde Preparaciones y Entrenar. Ese vacío no cambia
los derechos ni el estado del plan.

Una actividad de reloj recibida después de perder Pro no abre otra ejecución
adaptativa si aún no existía: se conserva la actividad original del dispositivo.
Las ejecuciones ya abiertas sí permiten la continuidad y el cierre. Las pruebas
de Apple y Garmin mantienen sus contratos para los demás casos.

Verificación en **entrenaop-dev**, sin tocar producción:

- Historial CLI local/Dev coincidente; migración `20261102103402` aplicada.
- Cinco pruebas SQL con fixtures aislados y `ROLLBACK`: nuevo contrato de Pro,
  vista previa, descarte, Apple completion y Garmin automatic completion. Cubren
  Pro vigente, retirada/caducidad, consulta, tres entradas, revocación entre lectura
  e inicio, continuidad/cierre reales, descarte, propiedad y servicios Free.
- En jcharjim, comprobación transaccional de las dos sesiones pendientes:
  **seis inicios rechazados por `pro_required`, ninguna ejecución creada** y
  consulta de las dos pautas conservada. No se modifican concesiones ni sesiones.
- `flutter analyze` limpio y batería completa de raíz: **1.671 correctas y una
  omisión previa**. Ocho pruebas nuevas de la consulta Free, seis de inicio/vista
  previa y una de Inicio. Después se comprueba también la vista previa Free a
  320 px y texto 2× dentro de su batería focal de 18 pruebas correctas.
- Asesores de seguridad consultados. Existen avisos generales de configuración
  y funciones definer del proyecto; esta entrega comprueba las ACL afectadas y
  no presenta esos avisos como una auditoría global resuelta. El núcleo y
  `require_pro_access` siguen sin EXECUTE directo para `authenticated`, y éste
  tampoco tiene INSERT en `workout_executions`.

El bloqueo ya protege a los clientes instalados que usen Dev. Los nuevos textos
y controles de la app requieren compilar e instalar la revisión desde Mac y
aceptar el recorrido físico. Los ensayos deportivos antiguos que conceden Pro
temporalmente a todos los perfiles no se ejecutan sobre las cuentas reales;
la nueva prueba comercial utiliza exclusivamente fixtures propios aislados.

**COM-021 · 28/10/2026:** referencia general actual 3,99 €/mes y 39,99 €/año;
la presentación se actualiza y el precio del proveedor sigue gobernando la compra.
Test Store EUR actualizado y releído el 28/10: 39.990.000 microunidades anual y
3.990.000 mensual. El perfil CLI `entrenaop-dev` sí conserva autenticación; el
fallo previo era del perfil por defecto. La evidencia del 13/10 más abajo es
histórica. No se simula otro precio encima del proveedor ni se modifican compras
anteriores.
El 19/12 Javier confirma 34,95 €/año para militares mientras mantengan esa
condición. La acreditación y su renovación en las tiendas siguen pendientes;
las ventas siguen pendientes.

**Actualización del 20/12:** se sustituye el descuento militar de un solo año
por la tarifa recurrente de 34,95 €/año. El código local incorpora solicitudes,
aprobaciones administrativas y la selección verificada del producto propio
`entrenaop_pro_military_annual`. La migración de solicitudes se aplica en Dev
y las pruebas SQL de aprobación, cobertura y conciliación pasan en rollback.
Se configura el producto anual recurrente en App Store Connect (Apple ID
`6849808387`, en preparación para el envío) y Google Play (`annual` activo),
ambos en España a 34,95 €. Se desactivan las ofertas temporales anteriores
de Apple (0 códigos comerciales, 10 de Sandbox) y Google Play. RevenueCat
contiene el paquete `$rc_annual` en la oferta `military` (`ofrng5d7f0114f8`),
con los dos productos vinculados al derecho `pro`; se mantiene `default` como
oferta general. Las funciones de conciliación están desplegadas en Dev y pasan
las pruebas de reconocimiento del nuevo producto. Antes de dar por cerrada
la prueba queda comprobar el precio, compra y renovación en cada dispositivo,
y la adquisición o cambio desde fuera de EntrenaOP.
La verificación anual no implica cancelación automática de la tienda. No hay
cobros comerciales, publicación móvil ni campañas de referidos habilitadas.

**Autorización y campañas del 20/12:** Admin permite autorizar directamente
la tarifa militar en la ficha de una cuenta, tras comprobar su acreditación.
Solo una aprobación vigente habilita el precio de 34,95 €. Los códigos de la
primera prueba ya no conceden elegibilidad, aunque se hayan canjeado antes.
La app actualiza la tarifa al recuperar el foco, mientras está abierta y antes
de iniciar una compra anual. La migración y las pruebas SQL se validan en Dev.

Las campañas generales de Pro cuentan con una vigencia, un precio del primer
año, renovación al precio ordinario y un cupo común a ambas tiendas. Admin
puede crear códigos compartidos o generar lotes de un uso. La reserva de una
plaza se valida y contabiliza en el servidor; comprar requiere la oferta
nativa correspondiente y la confirmación de la tienda. Una campaña nueva
requiere configurar sus ofertas en Apple y Google antes de activarla e
importar los códigos nativos de Apple. El flujo de reserva y confirmación
tiene pruebas SQL y de la app; el canje completo en móviles sigue pendiente.

**Campaña de prueba configurada el 20/12:** «Lanzamiento prueba» corresponde
a la suscripción anual ordinaria en España. Apple ofrece un pago por
adelantado de 24,99 € durante el primer año, seguido de 39,99 €/año, para
suscriptores nuevos o con suscripción caducada. Se generaron diez códigos de
Sandbox, con fecha de vencimiento 31/01/2027, y cero códigos comerciales.
Google Play tiene activa la oferta `lanzamiento-prueba` del plan `annual`,
determinada por la aplicación, etiquetada `rc-ignore-offer`, con 12 meses a
24,99 € y renovación ordinaria de 39,99 €. Finaliza el 31/01/2027 a las
23:00 UTC. Se registró la campaña en Supabase Dev con cupo global de dos
plazas, código compartido y los diez códigos de Apple importados. La compra
nativa de campaña y su confirmación por RevenueCat quedan por probar con
cuentas Free de cada plataforma. Las ventas comerciales permanecen cerradas.
Una consulta posterior confirmó la campaña activa, dos plazas sin reservar,
diez códigos de Apple disponibles y la cuenta Javier Test en Free. La
compilación local 1.52.2 (127), revisión `63bdaa71`, quedó instalada y abierta
en el Android de prueba; se sustituyó la versión de Google Play con la
autorización de Javier debido a la diferencia de firmas.

**Canje iOS confirmado el 20/12:** ambas cuentas reservan el código compartido,
Javier Test en Google Play y Javier en Apple. Javier confirma que ambos
dispositivos muestran la rebaja. Tras resolver la autenticación de la cuenta
Sandbox de Apple, canjea el código personal que la app copia en la hoja de
App Store. Dev registra la confirmación de la campaña a las 17:57:21 UTC,
un evento `RENEWAL` de RevenueCat y Pro activo en `app_store` con el producto
`entrenaop_pro_annual`. El acceso se mantiene durante la vigencia confirmada
por Apple. Para probar la cancelación, se desactiva la renovación en Ajustes
del iPhone → Desarrollador → cuenta de Sandbox → Gestionar → Suscripciones.
La cancelación y expiración de esa compra se contrastan a continuación.
Queda pendiente la compra promocional completa en Android.

**Google Play, compra mensual y restauración · 20/12/2026:** Javier Test
compra `entrenaop_pro_monthly` por 3,99 EUR. Dev recibe `INITIAL_PURCHASE`
a las 22:22:26 UTC, con `play_store`, `SANDBOX` y Pro activo.
Javier confirma que Restaurar compras mantiene Pro y 3,99 EUR; la conciliación
del servidor consta a las 22:23:42 UTC. Se reciben `RENEWAL` a las 22:27:53
y 22:32:37 UTC y 22:37:52 UTC, todas por 3,99 EUR. Los avisos llegan 39, 24 y 38 segundos
después de la vigencia anterior. Mi suscripción permite reconciliar tras
el vencimiento y reconsultar la vigencia durante un periodo acotado, manteniendo
el derecho sujeto a la respuesta autorizada del servidor.
Google confirma otras dos renovaciones a las 22:42:52 y 22:47:52 UTC.
Javier cancela la renovación; RevenueCat recibe `CANCELLATION` a las
22:51:02 UTC y el servidor mantiene Pro hasta las 22:52:14 UTC. El acceso
efectivo vuelve a Free al vencimiento y el proveedor envía `EXPIRATION` a
las 22:52:57 UTC, con estado inactivo confirmado. Queda acreditada la compra,
restauración, renovación, cancelación y caducidad de la modalidad mensual.

Al reactivar «Lanzamiento prueba», Javier Test recupera su propia reserva
de 24,99 EUR. Justo después de caducar la mensualidad, la aplicación mostraba
una compra pendiente sin haber abierto la hoja de Google Play. No se recibe
ningún evento de compra de campaña y el servidor conserva Free. Se actualiza
la información del SDK de RevenueCat antes de decidir si existe una compra
activa, evitando que la caché de la suscripción anterior impida abrir la
tienda.

Con la revisión local Android `6d4eb8c4` (compilación 127), Javier Test
completa la compra de campaña en Google Play por 24,99 EUR. Dev registra
`INITIAL_PURCHASE` a las 22:59:26 UTC, Pro activo y la reserva confirmada.
Mediante Play Billing Lab se reciben dos `RENEWAL` a las 23:02:48 y
23:03:51 UTC. A las 23:04:56 UTC el servidor confirma Pro activo, producto
`entrenaop_pro_annual`, entorno SANDBOX y precio de renovación de 39,99 EUR.
Queda pendiente cancelar la anualidad de campaña y comprobar la contratación
y renovación de la tarifa militar de 34,95 EUR en Android. Javier pospone
estas pruebas hasta su próxima sesión.

**Google Play, tarifa militar · 21/12/2026:** se confirma la cancelación
de la anualidad de campaña a las 23:08:45 UTC del 20/12 y su `EXPIRATION` a
las 23:33:42 UTC. Javier aprueba la solicitud militar de Javier Test y realiza
la compra nativa de `entrenaop_pro_military_annual`. Dev recibe
`INITIAL_PURCHASE` a las 06:06:33 UTC y verifica Pro activo en SANDBOX
por 34,95 EUR. RevenueCat registra `RENEWAL` a las 06:37:35 UTC. La consulta
de las 06:42:12 UTC confirma el mismo producto, importe de 34,95 EUR,
Pro activo y vigencia ampliada hasta las 07:06:27 UTC. Se verifica la primera
renovación militar en Google Play, igual que en Apple Sandbox. Los cobros
reales continúan desactivados.

**Ejecución de incidencias de pago y devolución · 21/12/2026:** se añaden
pruebas de rechazo de la compra y reintento, de `BILLING_ISSUE` con gracia
vigente, expiración, renovación recuperada y devolución con y sin una compra
todavía vigente. El webhook concilia siempre la instantánea del proveedor;
no deduce el derecho a partir del tipo de evento por sí solo.
En el iPhone debug de Dev, Mi suscripción permite abrir la hoja nativa de
solicitud de devolución de Apple únicamente con una suscripción Sandbox
activa de esa tienda. La presentación nunca retira Pro por solicitarla:
el acceso efectivo depende de la confirmación del proveedor.
Validación local: 26 pruebas de las funciones RevenueCat, 2.028 pruebas del
deportista (una omisión preexistente), incluidas las comprobaciones de
arquitectura, y análisis Flutter sin incidencias.
Mac mini: compilación iOS debug sin firma con la configuración nativa de Dev,
revisión `6dce8713`, versión 1.52.2 (127), generada correctamente. Se conservan
las modificaciones locales de los esquemas de Xcode. El iPhone físico no está
disponible para instalarla; no se ha distribuido una compilación de tienda.
Queda pendiente la aceptación nativa: Google Play Billing Lab (gracia,
suspensión y recuperación), rechazo de compra inicial, devolución de la
última compra con retirada de acceso en Play Console; en iPhone, desactivar
compras/renovaciones en Ajustes de cuenta Sandbox y probar la hoja de
devolución aprobada y rechazada. [Google Play](https://developer.android.com/google/play/billing/test),
[Apple, fallos de cobro](https://developer.apple.com/documentation/storekit/testing-failing-subscription-renewals-and-in-app-purchases),
[Apple, devoluciones](https://developer.apple.com/documentation/storekit/testing-refund-requests).

La documentación de Apple confirma que la gestión de suscripciones muestra
las opciones de renovación del grupo. La anualidad militar propia puede
quedar expuesta fuera de la app si comparte el grupo con la anualidad
ordinaria. En Google Play también debe comprobarse la opción de resuscripción
del plan militar. La aceptación de la elegibilidad externa sigue pendiente:
usar una cuenta de EntrenaOP sin acreditación y verificar las opciones de la
tienda, incluyendo el caso de una acreditación retirada. No se modifican las
tarifas ni se retiran derechos de compras válidas durante esta comprobación.
[Apple, suscripciones](https://developer.apple.com/app-store/subscriptions/),
[Google Play, planes base](https://support.google.com/googleplay/android-developer/answer/140504).

En la consulta directa del 21/12, el plan militar `annual` de Google Play
tiene 34,95 EUR en España, renovación automática, 14 días de gracia y 46 de
suspensión. «Volver a suscribirse» estaba permitido: una cuenta con una compra
caducada podía contratar de nuevo desde Play Store. Javier confirma desactivar
esa vía para exigir la comprobación de elegibilidad en EntrenaOP al volver
a contratar. Play Console confirma el guardado con «No permitir», conservando
el plan activo, la renovación automática y 34,95 EUR en España. Queda por
comprobar la ausencia de esa vía en el dispositivo tras caducar la compra.
Google Play también ofrece planes de transición por pérdida de elegibilidad;
el plan militar actual está marcado como retrocompatible y por ello no permite
configurar un destino. Queda por estudiar el contrato de un plan de transición
al anual ordinario y su programación por servidor, antes de modificar el
esquema comercial. [Planes de transición de Google](https://support.google.com/googleplay/android-developer/answer/18920203).

En Android, tras elegir el método de prueba rechazado, forzar la renovación
en Play Billing Lab volvió a registrar `RENEWAL` a las 07:16:31 UTC por
34,95 EUR. No acredita un impago. Se pide volver a seleccionar el método que
rechaza y esperar a la renovación natural, con vigencia hasta las 07:45:50
UTC. La aceptación nativa de incidencias sigue abierta.

La renovación natural de las 07:45:51 UTC todavía se procesa por 34,95 EUR.
En la siguiente, Play Console confirma un pedido de prueba cancelado por
0,00 EUR a las 08:15 UTC. RevenueCat registra `CANCELLATION` y `BILLING_ISSUE`
a las 08:16:32 UTC, y `EXPIRATION` a las 08:21:30 UTC. La vigencia final
queda en 08:20:50 UTC, cinco minutos después de la vigencia anterior,
y el servidor confirma Free a las 09:06:32 UTC. No se observó en directo
el acceso durante la gracia, pero se acredita la expiración tras el impago.
Javier autoriza devolver la última renovación cobrada de prueba de 34,95 EUR
con retirada de acceso. Play Console registra `Reembolsado` a las 09:07:41
UTC y total de 0,00 EUR. La consulta de las 09:08:44 UTC mantiene Free y
todavía no muestra un nuevo evento tras el reembolso. La suscripción ya estaba
caducada: sigue pendiente comprobar la retirada inmediata de un Pro activo,
la recuperación del pago y el rechazo de la primera compra en Android.

**Campañas desactivadas y listado ADMIN · 20/12/2026:** detener una campaña
oculta su oferta de Promociones incluso si ya se había reservado. Las reservas
quedan conservadas y, al reactivar, se recupera la misma asignación. Una
compra previamente iniciada o canjeada directamente en la tienda se puede
confirmar mediante el evento autorizado de RevenueCat. Los códigos Apple
ya entregados requieren gestión en la tienda para impedir su uso externo.
El resumen paginado de cuentas incorpora el estado de preparador y si
la acreditación militar está vigente, junto al correo y el acceso Pro.
La visibilidad está reservada a la misma autorización administrativa existente.
La migración `20261220222900` está aplicada en Dev, con pruebas SQL de
paginación, permisos, distintivos, suspensión y recuperación de reservas
con `ROLLBACK`. La campaña de prueba sigue desactivada, con dos reservas y
una compra confirmada. La consulta real de Javier Test devuelve cero campañas
visibles. Análisis limpio, 2.024 pruebas de deportista y 420 de ADMIN correctas
(una y dos omisiones previas, respectivamente).

**Gestión desde Mi suscripción:** acceso a la hoja de gestión de StoreKit en
iPhone y al enlace de la tienda de origen para Google Play o la gestión en
otra plataforma. El botón no concede ni revoca acceso; al regresar y al
vencimiento se consulta el servidor. La pantalla Promociones agrupa la
acreditación y el canje en tarjetas independientes, con espacio entre
acciones y una referencia de solicitud más compacta.
Una prueba SQL transaccional en Dev comprobó que la cancelación de la
renovación mantiene Pro mientras la fecha de vigencia es futura y que la
cuenta vuelve a Free al vencimiento, incluso si queda pendiente el aviso de
expiración de la tienda. La transacción se revertió íntegramente.
En la cuenta real de prueba, Apple envió `RENEWAL` a las 18:33:25 UTC del
20/12 y `CANCELLATION` a las 18:35:16 UTC. A las 18:38:16 UTC el servidor
seguía concediendo Pro hasta las 19:09:21 UTC, la vigencia registrada de
la compra de prueba. RevenueCat recibió `EXPIRATION` a las 19:09:35 UTC.
La consulta de solo lectura de las 19:12:28 UTC confirmó la cuenta en Free,
con el estado de RevenueCat inactivo y sin otra fuente vigente de Pro.

**Compra mensual de prueba del 20/12:** Javier realizó una compra en iPhone
tras la acreditación militar. RevenueCat registró `PRODUCT_CHANGE` y
`RENEWAL` a las 19:39:56 UTC para `entrenaop_pro_monthly`, y el servidor
concedió Pro SANDBOX. La consulta directa del proveedor confirmó el importe
de 3,99 EUR. A las 19:42:50 UTC se renovó el mismo producto por 3,99 EUR,
con vigencia hasta las 19:45:50 UTC y acceso Pro confirmado en Dev. No consta
una compra del producto anual militar `entrenaop_pro_military_annual` hasta ese momento.
Tras sucesivas renovaciones mensuales, RevenueCat registró `CANCELLATION`
a las 19:56:51 UTC y `EXPIRATION` a las 19:58:06 UTC. La consulta de las
19:58:47 UTC confirmó el retorno a Free tras el vencimiento mensual.

**Compra anual militar del 20/12:** Apple confirmó la suscripción
`entrenaop_pro_military_annual` a 34,95 EUR en Sandbox, iniciada a las
20:02:46 UTC. Los eventos `PRODUCT_CHANGE` y `RENEWAL` llegaron a las
20:02:51 UTC; la consulta de las 20:04:49 UTC confirmó Pro activo, con
vigencia hasta las 20:38:46 UTC. El iPhone mostró 34,95 EUR/año en la hoja
de gestión de Apple. El 20/12 a las 20:38:19 UTC RevenueCat registró la primera
renovación del mismo producto y el servidor conservó Pro SANDBOX, el importe
34,95 EUR y la vigencia hasta las 21:14:46 UTC. Consulta de las 20:38:58 UTC:
acceso Pro efectivo e importe confirmado. Se acredita la recurrencia de la
tarifa militar anual en Apple en el entorno de pruebas.
Javier observó que Mi suscripción conservaba el estado Free al regresar de
la compra. Se corrige el refresco al cerrar la oferta y se comprueba de nuevo
si la confirmación tarda. La consulta de acceso incorpora los datos de la
suscripción vigente y el último precio informado por RevenueCat; las funciones
de conciliación Dev v22 los conservan sin intervenir en los derechos Pro.

Javier identificó que la hoja de StoreKit puede abrir una cuenta distinta o
fallar en Sandbox. Mi suscripción ofrece también la ruta manual de Apple.
Los accesos públicos se llaman «Promociones»; la acreditación pasa a un
desplegable de tarifas especiales y el precio se muestra tras su aprobación.

Javier confirma que al completar el canje de Apple tenía que volver atrás
manualmente para ver Pro. La pantalla Promociones retorna al origen cuando
la compra y el acceso Pro están confirmados por el servidor. Si llega una
confirmación tardía, vuelve a comprobarse automáticamente durante un periodo
acotado sin repetir la compra. Si se abrió por enlace directo, muestra Mi
suscripción tras confirmar. Se prueba el retorno inmediato y diferido.

**Primera prueba, sustituida:** el 20/12 se configura en Google Play la oferta `militar-anual` del plan
`annual`, activa en España, 34,95 € por 12 meses, seguida del precio base.
Etiqueta `rc-ignore-offer` para excluirla de la selección automática de
RevenueCat; la app de pruebas selecciona explícitamente el plan normal o
la oferta militar después de validar el código con el servidor. La migración
de códigos militares está aplicada únicamente en Dev y la prueba SQL termina
en rollback. Admin emite códigos individuales y puede importar códigos nativos
de Apple. La oferta «Militar anual» de Apple también está configurada en
España con 34,95 € el primer año; se generan e importan diez códigos de
Sandbox con caducidad 31/01/2027 y cero códigos de producción. Queda pendiente
crear la cuenta específica Sandbox, ejecutar los canjes militares en móviles y acordar la renovación de
la tarifa militar en años sucesivos. La oferta de prueba no habilita ventas
ni modifica la versión de producción.

El 20/12 se instala por Xcode la compilación local 1.52.2 (127) Debug de Dev
en el iPhone 12. Javier completa una compra anual ordinaria a 39,99 € en
Sandbox. Apple muestra la confirmación de prueba sin cobro. Se comprueba
el evento `INITIAL_PURCHASE` recibido en Supabase y el acceso Pro activo
`app_store` en la cuenta correspondiente, confirmado por Javier al volver
a Mi suscripción. Al reanudar la app desde la hoja de compra se detecta
un refresco que desmontaba la pantalla antes de terminar la confirmación.
El panel Free conserva el recorrido durante esa consulta; se sigue
validando el acceso en servidor. Las pruebas cubren la vuelta del diálogo
en la oferta directa y al entrar desde un bloqueo Pro. Queda repetir el
recorrido completo en el iPhone y la prueba de Android.


## Estado contrastado con código y Dev · 20/10/2026

Revisión solicitada por Javier tras advertir que se estaban arrastrando listas
históricas de pendientes. Se contrastan cliente Flutter, inyección/configuración,
repositorio y pantalla administrativa, funciones Edge, migraciones locales y
metadatos de Supabase Dev. No se modifica código, configuración ni cuentas.

### Implementado y comprobable

- **Free/Pro y cuotas 8/4/1:** controles de servidor y cliente, triggers de
  ejercicios/sesiones y guardas de programas instalados en Dev. Las pruebas SQL
  cubren límites, revisiones, exclusión del catálogo, edición e historial tras
  perder Pro. No están pendientes de implementación ni deben presentarse como
  nuevas tareas que Javier tenga que demostrar para poder avanzar.
- **Gestión desde Cuentas y Pro:** listado, búsqueda, regalos con vigencia y
  retirada; permisos del responsable separados del contenido administrativo y
  de la relación profesional. Las compras vigentes se conservan al quitar regalos.
- **Programas:** pausa, reanudación y elección de una sola plaza al perder Pro
  con más de uno. Javier confirma que funciona Pro con dos → retirar Pro → elegir
  uno → otro pausado. También acepta la continuidad visual de UI-061.
- **Compras Test Store:** catálogo, compra, restauración, UUID de cuenta, precios
  del proveedor, confirmación con reintentos y estados de error/cancelación
  implementados. Dev contiene registros SANDBOX de mensual y anual, ambos con
  origen `test_store`; eso acredita integración previa, no ventas de las tiendas.
- **Backend de compras:** `revenuecat-sync` y `revenuecat-webhook` activos, versión
  6, en Dev; entorno SQL SANDBOX. Conciliación canónica, autenticación, separación
  de entornos, repetición de eventos y respuestas antiguas ya están implementadas
  y tienen pruebas. No listar esos mecanismos como código inexistente.

La revisión confirma 169 migraciones local/Dev coincidentes. Se ejecutan de nuevo
las 18 pruebas de las funciones de RevenueCat: todas correctas. La batería raíz
más reciente conserva 1.128 pruebas correctas y una omisión previa; el código,
SQL y pruebas no han cambiado desde ese guardado, por lo que no se repite solo
por actualizar este estado. Las comprobaciones físicas no realizadas conservan
su límite de evidencia; no se convierten en funcionalidades por desarrollar.

### Trabajo real antes de vender

1. **Integración con tiendas nativas:** `ProPurchaseConfiguration.enabled` exige
   desarrollo, debug, móvil y clave `test_`. `AppConfig` e inyección solo leen
   `REVENUECAT_TEST_API_KEY`. Falta incorporar la configuración Apple/Google y
   habilitación por entorno apropiada; no basta conectar productos externos.
   El webhook también compara con un único `REVENUECAT_APP_ID`: hay que
   concretar la autorización de las apps nativas de ambas plataformas, además
   de la app Test Store, conservando la separación de entornos.
   La disponibilidad actual de cuentas y productos externos no se ha vuelto a
   consultar y no se infiere de los registros SANDBOX de Dev.
2. **Gestión de una suscripción pagada:** no hay enlace ni llamada a la gestión
   de suscripciones de la tienda desde Mi suscripción. El panel actual consulta
   acceso y prueba compras; la gestión de regalos del admin no sustituye esa
   operación para quien paga.
3. **Condiciones y privacidad:** desde la revisión de Ajustes del 02/11 ambos
   botones abren documentos públicos de la versión de pruebas, también accesibles
   sin cuenta. Ya no están deshabilitados. Sigue pendiente completar/revisar los
   documentos definitivos para la contratación real; esta información no acredita
   un cierre jurídico ni habilita ventas.
4. **Recuperación automática de conciliación:** existe consulta al proveedor al
   comprar/restaurar o pulsar la sincronización. Al volver a la app,
   `ProAccessBuilder` solo lee `get_my_pro_access` y no existe un barrido programado
   de RevenueCat en el repositorio. Un webhook perdido puede exigir consulta
   manual para actualizar una renovación. Falta decidir e implementar la
   recuperación automática antes de usarlo para ventas.

Después de completar esa integración corresponde comprobar compras y ciclo de
vida en los sandboxes nativos. La aceptación de mensual/anual y restauración de
las tiendas sigue siendo diferente de Test Store; no se inventa como realizada.
La integración y la revisión de producción se mantienen dentro del mismo bloque,
sin habilitar cobros ni tocar producción durante esta revisión. Las pruebas
concurrentes del servidor pendientes son trabajo técnico del agente, no una
petición de que Javier repita manualmente los accesos ya aceptados.

El siguiente trabajo recomendado es preparar el contrato de configuración de
compras nativas, conciliación y gestión de la suscripción con estos cuatro huecos
identificados. No dar el bloque completo por cerrado ni continuar añadiendo
listas genéricas de pruebas sin volver a contrastarlas con el código.

## Programas guiados y pausa · COM-019 · 20/10/2026

Free: 1 programa guiado activo, 8 ejercicios propios y 4 familias de sesiones
propias. Pro amplía esas cuotas y mantiene los programas adaptativos existentes.
Las sesiones oficiales sueltas y los entrenamientos registrados no consumen
plazas personales. Pausar libera la plaza de programa y retomar conserva su
fase y resultados, sin límite de alternancias.

La ficha consulta el acceso y contador del servidor. Iniciar o retomar con la
plaza ocupada devuelve `free_guided_program_limit` y abre la invitación
contextual a Pro; no cambia el seguimiento ni los derechos localmente.
**COM-020 corrige la caducidad:** con cualquier cantidad superior a uno en Free
hay que elegir qué programa mantener. Hasta elegir, el servidor impide nuevas
sesiones guiadas y avances; la elección pausa los demás conservando fase e
historial. Se permite terminar sesiones ya abiertas. Cancelar una renovación
conserva Pro hasta su vencimiento real. No se modifica ni cancela una compra
por esta regla. [Contrato de programas](PROGRAMAS_GUIADOS.md).

La validación final figura en [Roadmap](ROADMAP.md). El cierre comercial continúa
abierto: esta entrega no acredita compra/restauración física ni los sandboxes
reales de Apple y Google.

## Anual y confirmación tardía · COM-018 · 13/10/2026

Javier realiza la compra anual de Test Store como Free y comunica que permanece
en la oferta; al restaurar aparece Pro hasta el día siguiente. Dev registra
INITIAL_PURCHASE el 13/10 a las 23:01:45 (Madrid) para `jvr.trainer@gmail.com`,
producto `entrenaop_pro_annual`. La consulta posterior acredita Pro de origen
RevenueCat, SANDBOX y primera vigencia hasta el 14/10 a las 00:01:43.
La respuesta inicial no se conserva: el retraso entre compra y confirmación
es compatible con la única consulta anterior, pero no se da por trazado su
error concreto. No se modifica la compra ni se concede un regalo para ocultarlo.

Después de comprar, o detectar un recibo activo, el repositorio comprueba acceso
hasta tres veces, con seis segundos entre intentos y doce segundos de límite
por respuesta. Una respuesta Free o un fallo temporal de confirmación no emite
otra compra. Rechazar identidad corta los reintentos. Solo el servidor confirma
Pro; agotarlos mantiene pendiente y ofrece comprobar después. La regresión
Free → confirmación tardía Pro cambia la oferta a «Ya tienes Pro» automáticamente,
sin restaurar ni reiniciar. No se altera la cadencia de servidor de cinco segundos.

Mi suscripción muestra fecha y hora locales para SANDBOX y explica que tiene
todas las funciones Pro, con periodos acelerados y sin cobro. El anual de Test
Store renueva cada hora, hasta su ciclo acelerado; una anual comercial tendrá
su periodo de un año. No se transforma la vigencia del proveedor ni se añade
un año en el cliente. [Documentación oficial de Test Store](https://www.revenuecat.com/docs/test-and-launch/sandbox/test-store).

Test Store no acredita restauración desde el historial de una cuenta de tienda:
su simulador Android devuelve historial vacío. El botón puede consultar/conciliar
el estado de esa cuenta en nuestro servidor, como ocurrió aquí; las restauraciones
de Apple/Google y transferencias mantienen su aceptación en sandboxes nativos.
[Implementación del simulador](https://github.com/RevenueCat/purchases-android/blob/main/purchases/src/main/kotlin/com/revenuecat/purchases/simulatedstore/SimulatedStoreBillingWrapper.kt).

Verificación: análisis limpio, 45 pruebas Pro y 776 completas de raíz correctas,
con la omisión web existente. Se comprueban retraso, fallo temporal, pérdida de
identidad, límite de intentos y respuesta que no llega, sin duplicar compras.
Capturas de 390/320 px revisadas. APK debug Dev compilada e instalada por reemplazo
en Samsung a las 23:11 (Madrid), conservando datos. La anual actual permanece
activa; repetir compra desde Free en el móvil actualizado todavía es pendiente.
No hay cambios en admin, SQL, funciones, dependencias ni producción. Free/Pro
sigue abierto; la prueba no acredita restauración real ni cobros comerciales.

## Aceptación manual y pendientes de cierre · 13/10/2026

Javier confirma que modificar fechas desde el admin parece funcionar bien.
El aviso comunicado después de retirar el regalo se atribuye por su aclaración
a un iPhone cuya app todavía no había actualizado; no acredita una regresión
de la APK Android nueva. La consulta propia realizada tras esa retirada devuelve
Free, sin fuente, con cuotas 8/4. No se cambia el acceso para esta comprobación.
La confirmación de fechas no identifica expresamente plataforma ni acredita
por sí sola la batería completa de compras.

El cierre técnico todavía requiere aceptación móvil de cuotas 8/4 y conservación
del borrador, continuidad de recursos/historial al retirar Pro, compra mensual y
anual desde Free sin regalo vigente, retorno a Mi plan sin reinicio, cancelación,
fallo, restauración y cambio de cuenta. Deben comprobarse 3,99 €/mes y
29,99 €/año en el catálogo mostrado por el móvil. Falta actualizar iPhone y
repetir allí los recorridos pertinentes. SQL y pruebas automatizadas anteriores
conservan su alcance y no sustituyen la confirmación física de esos estados.

Ventas reales siguen sin habilitar: productos y configuración de App Store y
Google Play, política de restauración/transferencia, sandboxes nativos,
recuperación ante eventos perdidos e información contractual conservan sus
pendientes. No se presenta el cierre de pruebas de beta como autorización para
cobrar. El siguiente recorrido recomendado continúa siendo Android debug:
Free → compra de prueba → Pro → Mi plan → restauración/caducidad.

## Directorio y responsable único · COM-017 · 13/10/2026

Javier pide una lista de cuentas y confirma que él será el único responsable
de su administración. Cuentas y Pro muestra correo y un resumen de Free/Pro,
regalo y suscripción (incluido el entorno de prueba). Se carga al entrar, permite
búsqueda parcial sin distinguir mayúsculas y navega por páginas de 25 cuentas.
Al pulsar una fila abre la ficha de COM-016; volver conserva búsqueda y página
y actualiza el resumen tras los cambios. No incluye metadata de Auth, datos
bancarios, entrenamientos ni recuentos de recursos en el listado.

`account_manager_user_id`, privado en la configuración comercial de servidor,
identifica un único responsable; la migración empieza sin asignar a nadie.
`can_manage_pro_accounts()` exige identidad coincidente y permiso administrativo.
Lista, consulta y concesión/retirada —incluidas las RPC antiguas— comprueban
ese permiso. Otros administradores pueden editar contenido sin ver ni gestionar
cuentas. La entrada visual y ambas rutas administrativas también lo consultan.
Solo operaciones de confianza pueden cambiar el responsable; no hay un selector
para autoasignarse desde Flutter.

Dev asigna la cuenta administrativa existente `jcharjim@gmail.com`, con regalos
habilitados y compras SANDBOX conservadas. Verificación: análisis limpio,
108 pruebas admin y 770 raíz correctas, con las omisiones web existentes;
compilación web correcta y capturas de listado/ficha a 900/390/320 px revisadas.
SQL de directorio/permisos, regalos y cuotas con ROLLBACK antes y después del
despliegue; 141 migraciones coincidentes y consulta real del listado como Javier
verificada sin cambiar cuentas. Producción no se despliega ni activa; el bloque
de pagos sigue abierto.

## Pro gratuito administrado por Javier · COM-016 · 13/10/2026

Javier confirma Pro gratis para familiares, pareja y beta testers, administrado
desde su propio panel. Una concesión gratuita no crea una suscripción ni cobra,
y administración no concede Pro por sí misma. Retirar un regalo deja Free solo
si no hay otra fuente vigente de Pro, como una compra.

Javier autoriza implementar la ampliación. **Cuentas y Pro**, accesible desde
Programas o `/accounts`, resuelve la ficha por correo exacto y muestra por separado regalo
y suscripción vigente, sus fechas y los recursos propios. Permite regalar Pro
durante 1/7/30/90/365 días, hasta una fecha elegida o sin fecha de fin, con motivo
y confirmación. Retirar el acceso gratuito también retira las concesiones
manuales antiguas de Dev, conservando su auditoría; nunca cambia compras.

`pro_gift_grants` registra concesión y retirada, actor y motivo. No admite
lectura ni escritura directa del cliente. Las RPC comprueban `is_admin()` y
el responsable único añadido en COM-017. Para modificar regalos exigen también
`gift_management_enabled`, cerrado por defecto. Dev lo tiene
habilitado; producción no se despliega ni activa. El acceso del servidor combina
regalos, concesiones de prueba anteriores y compras vigentes. Solo una fuente
`administrative_gift` permite fecha final nula en el contrato de Flutter.
La app debe actualizarse antes de utilizar regalos indefinidos: una beta
anterior todavía exige fecha final para Pro. El deportista consulta el resultado
desde Perfil → Mi suscripción → Actualizar acceso.

**Compatibilidad en Android físico, 13/10 a las 22:51 (Madrid):** Javier comunica
error persistente al consultar acceso con `jvr.trainer@gmail.com` después de
cambiarlo en admin. El RPC propio autenticado devuelve correctamente Pro de
origen `administrative_gift`, sin fecha final y sin cuotas. La APK instalada
en el Samsung tenía fecha de actualización 21:27, anterior al soporte de
regalos indefinidos añadido en COM-016; la versión anterior rechaza esa vigencia.
Pasan las 15 pruebas de interpretación/presentación de acceso, incluida esa
instantánea. Se recompila la APK debug Dev con la configuración Test Store y
se instala con reemplazo, sin desinstalación ni borrado de datos; Android confirma
instalación a las 22:51. No se modifica ni retira el regalo ni se cambian compras.
La comprobación de la pantalla por Javier después de abrir esta APK sigue
pendiente. Actualizar el admin no actualiza automáticamente las apps instaladas.

Comprobación previa de COM-016 al 13/10: análisis limpio en ambas apps,
770 pruebas de raíz y 98 de admin correctas, con sus omisiones web preexistentes;
39 pruebas Pro.
Compilación web del admin correcta y capturas de escritorio y móvil revisadas.
Las pruebas SQL de regalos, cuotas y conciliación pasan con ROLLBACK tras
desplegar en Dev; el historial
contiene 140 migraciones coincidentes. No se concede ni retira ningún regalo
a una cuenta real durante esta implementación. No cierra el bloque de pagos.

RevenueCat conserva el control de compras y eventos de las tiendas. Nuestro
backend actual solo acepta productos de suscripción configurados; el botón
Grant de RevenueCat crea promociones independientes y no debe presentarse
como equivalente al Pro manual ya implementado en EntrenaOP.

## Estado actual · COM-013/014 · 13/10/2026

La integración inicial de Test Store existe en código: SDK móvil, catálogo,
compra/restauración y confirmación por servidor. Se han comprobado los contratos
con pruebas automatizadas y SQL transaccional en Dev. Javier autoriza después
crear la clave privada y conectar exclusivamente desarrollo. La migración y las
dos funciones están desplegadas; Dev habilita SANDBOX. El webhook autenticado
responde HTTP 200 y las peticiones sin autorización HTTP 401. Una compra mensual
simulada con el CLI oficial genera INITIAL_PURCHASE y el servidor verifica
su estado canónico y guarda Pro de Test Store, sin cobro. El recorrido de
aceptación nativa completa sigue pendiente. En la prueba posterior de Android
físico, Javier utiliza los tres botones del simulador y se acredita en servidor
una compra mensual para la cuenta secundaria, ahora Pro de origen RevenueCat.
El registro aportado no acredita por separado las respuestas visibles de
cancelación/error ni la pantalla final; tampoco acredita restauración. Javier
confirma Pro tras reiniciar y aporta un error de navegación al pulsar «Ir a
Mi plan» desde Mi suscripción; COM-015 lo reproduce y corrige, como se detalla
a continuación.
El [recorrido de configuración](../tools/payments_dev/README.md) concreta el
siguiente paso. El proyecto **EntrenaOP** (`bb91cf72`), Test Store y el acceso
`pro` con su catálogo están verificados. Javier autoriza el CLI oficial y su
sesión local limitada a este proyecto; no se conecta Gmail. Los productos
canónicos mensual/anual tienen **3,99 EUR y 29,99 EUR** y el catálogo público
utilizado por el SDK devuelve estos precios con configuración española. La
oferta `default` conserva los dos paquetes correctos y el producto auxiliar
sin asociaciones está archivado. Los precios USD de ejemplo permanecen como
alternativa en Test Store; no son tarifas comerciales aprobadas. Falta completar
la aceptación nativa. Las comprobaciones anteriores
conservan sus fechas y alcance.

**Bloque abierto · COM-010, aclarado por Javier.** Este chat continúa dedicado
a Free/Pro del deportista e incluye la conexión de pagos. Javier rechaza el cierre
provisional interpretado por el agente. El producto para entrenadores se estudiará
en otro chat; enseñarles la beta no decide su modelo comercial. Accesos, cuotas,
interfaz y gestión administrativa de pruebas están verificados en desarrollo;
la aceptación nativa de compras sigue pendiente dentro de este mismo trabajo. La recepción del
nuevo correo de alta y las pruebas reales en móvil conservan sus límites conocidos.
La cuenta principal conserva su Pro manual y recibe la transacción sandbox de
verificación. La secundaria nace Free y su prueba física posterior genera
INITIAL_PURCHASE el 13/10 a las 21:08, hora de Madrid; la consulta posterior
confirma Pro de origen RevenueCat, SANDBOX y el producto mensual. El móvil
conectado es un Samsung SM-A326B con Android 13. No se realiza ningún cobro.
Javier pide después dejar esa cuenta Free para repetir la prueba. A las 21:33
vence su último periodo y no habrá más renovaciones; la consulta de servidor
posterior devuelve `tier=free`, sin fuente de Pro. No se borran compras ni
historial ni se sustituye el estado canónico con una revocación SQL manual.
La compra mensual de Test Store renueva cada cinco minutos hasta finalizar su
ciclo acelerado; no representa un mes de acceso real. La comprobación inicial
del reloj SQL descartó una vigencia vencida. Posteriormente también se reciben
RENEWAL y EXPIRATION de esa compra inicial; el estado queda inactivo y el Pro
manual se conserva. La APK debug con clave pública Test Store compila y Javier
ejecuta después la app en el móvil. Restauración, respuesta visible de cada
opción y aceptación completa de tiendas reales siguen pendientes.

La ventana «Test Store Purchase» tiene textos ingleses literales en el SDK
Android de RevenueCat: «Test valid purchase», «Test failed purchase» y «Cancel».
Es el simulador del proveedor; no se modifica el SDK ni se cambia la traducción
del producto para ocultarlo. Los estados posteriores de EntrenaOP son españoles.
[Implementación oficial del diálogo](https://github.com/RevenueCat/purchases-android/blob/main/purchases/src/main/kotlin/com/revenuecat/purchases/simulatedstore/SimulatedStoreBillingWrapper.kt).

### Retorno a Mi plan · COM-015 · 13/10/2026

«Ir a Mi plan» apilaba otra navegación principal mediante `push`, duplicando
la clave de página de `StatefulShellRoute` y provocando la aserción
`!keyReservation.contains(key)` de Navigator. El acceso de servidor estaba
conservado: el reinicio mostraba Pro. El botón usa ahora `go` para acceder a la
navegación principal o a la preparación contextual, sin apilar otro shell.

La regresión reproduce la aserción antes del arreglo y pasa después desde
Mi suscripción y desde la oferta. El segundo recorrido compra como Free,
actualiza a «Ya tienes Pro» después de confirmar en servidor, retira los
controles de compra y abre Mi plan sin reiniciar. Análisis limpio, 37 pruebas
Pro y 768 de raíz correctas, con una omisión web preexistente. El arreglo debe
repetirse en el Android físico; no acredita todavía restauración ni todos los
estados visibles del simulador.

Javier pide probar el negocio con cuentas reales y retoma Free con 8 ejercicios
propios y 4 sesiones personales activas. Esta fase implementa derechos de
servidor, las cuotas y los accesos de la app. Pro se concede temporalmente en
desarrollo sin pagar. No representa una prueba gratuita de tienda, renovación
automática ni una compra. COM-006 describe la interfaz previa, ahora ampliada.

La cuenta sin concesión vigente es Free. Tener permiso de administración no
la convierte en Pro. `profiles.role` sigue siendo heredado y no se modifica.
Las concesiones del origen `development_manual` tienen fechas y actores; solo
las operaciones de confianza o las RPC administrativas autorizadas escriben.
Una configuración de servidor cerrada por defecto habilita estas RPC en Dev.
COM-016 sustituye su entrada por Cuentas y Pro y agrega regalos independientes;
la autorización sigue en servidor. No se cambia producción.

### Presentación según el acceso · COM-009

La ruta `/pro`, también desde URL directa o el ejemplo, vuelve a consultar el
acceso del servidor. Free conserva la oferta mensual/anual y «Seguir con Free».
Pro ve «Ya tienes Pro», su vigencia y contadores, con acceso a Mi plan o a la
preparación desde la que llegó. No se muestran precios ni invitaciones a pagar
o pasar a Free. «Volver» mantiene el retorno al origen. Mi suscripción muestra
«Conocer Pro» únicamente a Free. Durante carga o error de verificación no se
presupone Free: se conserva el reintento.

La consulta de solo lectura del 10/10 confirma dos cuentas con correo validado:
la principal conserva Pro de prueba y la segunda indicada por Javier es Free.
El acceso de esta última con su contraseña queda pendiente de su prueba.

Esta corrección de interfaz no concede ni retira derechos, modifica cuotas o
habilita cobros. La pantalla incluida por una guarda ya comprobada como Free
puede reutilizar la oferta; el servidor sigue autorizando cada operación.

### Cómo probar

1. Registrar una segunda cuenta en EntrenaOP Dev: nace Free. La cuenta elegida
   por Javier tiene Pro de prueba durante 30 días, hasta el 09/11/2026, sin cobro.
   La concesión inicial la aplica el operador de desarrollo con motivo registrado,
   sin inventar un actor administrativo; las RPC registran al admin autenticado.
2. Abrir Perfil → Mi suscripción para consultar acceso, vigencia y contadores.
   «Actualizar acceso» reconsulta al servidor; después de actualizar código se
   necesita un reinicio de la app para registrar el nuevo repositorio.
3. En admin Dev, con la cuenta responsable, abrir **Cuentas y Pro** desde el botón
   de Programas o `/accounts`. `/development-accounts` redirige a esa ruta.
   Elegir una cuenta de la lista, usando búsqueda parcial y páginas si hace falta.
   En la ficha, elegir duración o fecha y escribir motivo; confirmar la acción.
   Solo modifica acceso gratuito y conserva auditoría, datos y compras vigentes.
4. En Free, guardar ocho ejercicios propios y cuatro sesiones de cualquier tipo.
   El noveno ejercicio o la quinta sesión/duplicado debe invitar a Pro conservando
   el borrador. Editar mantiene la plaza; archivar una sesión la libera. El
   catálogo, las revisiones, las citas y las ejecuciones quedan excluidos.
5. En Pro, crear más recursos y entrar al programa. Retirar/caducar el acceso y
   comprobar que siguen el uso, la edición, agenda, resultados e historial,
   mientras nueva creación al alcanzar el límite y cálculo/adaptación requieren
   Pro. Una URL directa tampoco concede acceso.

Un error de verificación muestra reintento, no una oferta de pagar por defecto.
Las respuestas comerciales de servidor mantienen códigos estables para que los
editores distingan cuota de errores de red o permisos. Pro contextual abre la
configuración existente y Free abre la oferta. Las tarjetas y fotos se conservan.

### Límite pendiente: aceptación móvil y cobros

COM-013 añade compra, restauración y conciliación de Test Store en código,
con una fuente de derechos separada e idempotencia por evento y cuenta. Las
concesiones manuales no cancelan ni editan una compra. COM-014 conecta el backend
Dev; los botones de prueba requieren móvil debug con clave pública configurada.
Tiendas reales, renovaciones y
reembolsos completos conservan su validación pendiente; no se habilitan cobros.

## Acuerdo · COM-006 · 10/10/2026

Javier aprueba el descubrimiento Pro y la pantalla de contratación de la
conversación: primero implementar su interfaz, después conectar pagos. COM-004
mantiene 3,99 €/mes y 29,99 €/año para el mismo acceso Pro; COM-005 deja aplazado
el descuento militar. La renovación automática forma parte del diseño aceptado,
sin productos configurados ni garantía de mantener tarifas para siempre.

## Primera entrega · COM-006, anterior a los derechos COM-008

- Mi plan sin programa en curso incorpora descubrimiento Pro conservando
  preparaciones, tarjetas fotográficas y agenda. No elige una preparación cuando
  hay varias. No presenta un estado Free/Pro ficticio.
- Tropa y Mejora FAS incorporan la misma tarjeta en su ficha, con su contexto.
  Otros programas no anuncian generación por el hecho de estar en el catálogo.
- «Crear mi plan · Pro» abre `/pro`; «Ver un ejemplo» abre `/pro/example`, una
  explicación didáctica sin generar ni activar entrenamientos.
- El anual destaca total, equivalente mensual y ahorro frente a doce
  mensualidades. El mensual permanece visible. Cambiar modalidad solo afecta
  a la presentación.
- Cerrar o «Seguir con Free» recupera el origen mediante la pila. Desde el
  ejemplo, cerrar la oferta devuelve al ejemplo; cerrar este vuelve al origen.
  Una URL directa sin origen vuelve a Mi plan.
- El identificador y nombre de preparación son contexto de presentación,
  nunca autorización ni comprobación de propiedad.
- Perfil incorpora «Mi suscripción» (`/pro/subscription`), indicando contratación
  pendiente sin deducir derechos del antiguo `role`.
- Compra, restauración y enlaces contractuales están deshabilitados y
  explicados hasta conectar el servicio y completar su información.

**Límite de aquella entrega, superado parcialmente por COM-008:** interfaz inicial de desarrollo, no suscripciones
terminadas. Los accesos existentes a los programas siguen disponibles para
validar algoritmos. No hay bloqueo comercial de servidor, SDK de compras,
recibos, derechos persistidos, compra simulada ni selector local Free/Pro. No
se recupera la simulación retirada en COM-003. Los precios son la oferta
acordada, no productos obtenidos de una tienda. No habilitar cobros sin la
siguiente fase.

## Siguiente tramo del bloque abierto: comprobar compras desde el móvil

COM-008 concreta e implementa las cuotas propuestas en COM-007. El
[contrato vigente](PRODUCT.md) distingue recursos propios, revisiones, agenda e
historial; el contador visual refleja el servidor y no concede autorizaciones.

Javier elige compras de App Store/Google Play y RevenueCat para coordinar
productos y estados (COM-012). Supabase seguirá autorizando generación y
continuidad adaptativa. COM-013 instala el SDK y prepara la integración inicial;
COM-014 conecta Dev y verifica una transacción del proveedor hasta SQL. La
aceptación de compra/restauración desde la interfaz móvil sigue pendiente.

### Coste y crecimiento acordados · COM-012 · 13/10/2026

Se conserva Supabase y su PostgreSQL, autenticación, permisos y funciones de
servidor existentes. La elección busca reducir mantenimiento y coste total;
no afirma que un proveedor sea el mejor para cualquier aplicación. Cambiar
alojamiento exigiría comprobar también los contratos de acceso e integración,
además de comparar el precio de una base de datos aislada.

RevenueCat estándar es gratuito por debajo de 2.500 USD de ingresos mensuales
registrados; si no hay ingresos, su cargo es cero. Al alcanzar el umbral cobra
el 1 % del total registrado antes de comisiones e impuestos; si se vuelve a
quedar por debajo, vuelve a ser gratuito. Esta tarifa no elimina las comisiones
de tiendas o los costes de otros servicios.
[Facturación de RevenueCat](https://www.revenuecat.com/docs/welcome/set-up-revenuecat/account-management).

Se comienza con pruebas gratuitas. Para lanzamiento se recomienda presupuestar
Supabase Pro desde 25 USD/mes, con una instancia básica incluida y copias diarias
de base de datos; potencia, proyectos o consumo adicionales pueden aumentar
el coste. Es una previsión: no se contrata ni cambia ningún plan en esta tarea.
El precio de Supabase es independiente de los ingresos de EntrenaOP. La cuota
de usuarios activos incluida no acredita rendimiento con ese número de usuarios;
el dimensionamiento requiere pruebas de carga y medidas del algoritmo real.
[Precios de Supabase](https://supabase.com/pricing).

Antes de abrir ventas hay que:

1. Configurar tiendas y productos mensual/anual; utilizar sus precios localizados
   reales en oferta y botón de compra.
2. Vincular compras a la identidad estable de Supabase y definir cambios de
   cuenta, restauraciones y transferencias.
3. Comprobar eventos del proveedor en backend, procesarlos de forma idempotente
   y reconciliar derechos con fuente y vigencia. No permitir su autoasignación.
4. Integrar y revalidar la protección de generación/adaptación ya implementada
   con los estados de tienda, conservando historial, sesiones y recursos previos.
5. Conectar compra, restauración y gestión. Distinguir carga, acceso vigente,
   ausencia de acceso, compra pendiente y error de verificación; un fallo no
   equivale a Free ni debe pedir pagar otra vez.
6. Confirmar acceso desde el servidor y volver al contexto de preparación para
   configurar/revisar. Comprar no activa ni sustituye automáticamente programas.
7. Completar condiciones/privacidad y probar renovación, cancelación, caducidad,
   devolución, restauración, compra pendiente y cambio de cuenta en pruebas.

Los cobros web requieren configuración propia; el navegador no procesa compras
nativas móviles. No se añaden ahora pagos web ni una segunda app.

## Qué tendrá que configurar Javier

### Primer paso preparado · COM-011 · 13/10/2026

Javier confirma que su membresía Apple Developer está caducada. Para la primera
integración se prepara RevenueCat Test Store tras la elección de COM-012;
el proyecto externo se ha creado como **EntrenaOP**, con Test Store. COM-013 añade el
SDK y COM-014 verifica después una compra simulada, sin ventas reales. En el
registro de RevenueCat, la pantalla
de tarjeta permite **Add it later**: no hace falta añadirla para estas pruebas.
La tarjeta pagaría el servicio de RevenueCat; Apple/Google recibirán por separado
la información bancaria para sus ingresos cuando se preparen ventas.

1. Entrar en [RevenueCat](https://app.revenuecat.com/). El proyecto de pruebas
   creado se llama **EntrenaOP**, `bb91cf72`; no crear otro duplicado.
2. En **Apps & providers**, utilizar **Test Store**; puede venir creada en el
   asistente. No conectar Apple ni Google en este primer paso.
3. En **Product catalog**, preparar un único derecho **`pro`**, dos productos
   de prueba y una oferta **`default`** que contenga ambos paquetes:

| Producto propuesto de prueba | Duración | Paquete | Precio de lanzamiento de referencia |
| --- | --- | --- | --- |
| `entrenaop_pro_monthly` | Un mes | Monthly | 3,99 €/mes |
| `entrenaop_pro_annual` | Un año | Annual | 39,99 €/año |

Ambos productos deben conceder `pro`. La moneda y el precio que ofrezca el
catálogo de prueba se comprobarán en el panel; los euros anteriores no acreditan
productos reales de las tiendas. La app utilizará los precios localizados del
proveedor y no impondrá un símbolo de moneda sobre una cantidad distinta.

Test Store utiliza una clave pública de SDK propia y compras marcadas sandbox.
Se probará en compilaciones **debug**: el SDK Flutter no permite usar esa clave
en release y no se utilizará para la beta profile, TestFlight o pistas de Play.
La prueba inicial no sustituye la validación posterior de las tiendas nativas.
[Test Store y restricciones de compilación](https://www.revenuecat.com/docs/test-and-launch/sandbox/test-store).

### Contrato técnico de la integración inicial · COM-013

- Flutter inicia compras únicamente con una cuenta autenticada y su UUID de
  Supabase como App User ID. No se envían marcas, historial o datos deportivos
  al proveedor. Un cambio de cuenta debe descartar respuestas de la anterior.
- RevenueCat coordina las compras; Supabase conserva la autorización comercial.
  El resultado del SDK no concede Pro por sí solo: se confirma mediante backend.
- Se necesitan una función de servidor para recibir eventos autenticados y una
  consulta de conciliación con el proveedor. Los identificadores de evento evitan
  procesar duplicados; la conciliación resuelve demoras y desorden de entrega.
- La migración preparada almacena suscripciones separadas de `development_manual`, con
  proveedor, cuenta, entorno y vigencia. La autorización combinará las fuentes
  válidas; retirar un acceso administrativo no cancelará una compra de tienda.
- Sandbox solo autoriza en Dev. El webhook valida app y entorno; los secretos
  de API y del webhook permanecen en servidor. COM-014 configura estos valores
  y despliega ambas funciones únicamente en el proyecto de desarrollo.
- Cancelar la renovación conserva el acceso hasta su vencimiento. Caducar no
  borra recursos ni historial. El período de gracia solo conserva acceso hasta
  una fecha explícita del proveedor, sin añadir días propios. Un evento TRANSFER
  concilia origen y destino. Antes de las tiendas reales se debe acordar y
  configurar su política de restauración/transferencia; no se considera decidida
  por probar la conciliación técnica.

El SDK oficial 10.15.2 permite compra/restauración y lectura del catálogo. La
resolución añade únicamente este paquete y sus mínimos son compatibles con
Flutter 3.47.5, Dart 3.13.4 e iOS 15 del proyecto. Se conserva la oferta propia
de EntrenaOP, con tarjetas y precios localizados. El navegador no se habilita
como nuevo canal de venta en este primer tramo. La compilación iOS y la prueba
nativa siguen requiriendo el Mac y sus tiendas.

La aceptación requiere probar compra mensual/anual, cancelación del diálogo,
fallo, renovación/caducidad, restauración, cambio de cuenta, eventos duplicados
y derechos confirmados en servidor. Se necesitará una cuenta Free sin concesión
manual para observar la transición; el Pro de prueba vigente puede ocultarla.
La aceptación móvil completa y los sandboxes reales siguen pendientes. La
transacción Test Store de COM-014 acredita receipt y conciliación del proveedor,
pero no el diálogo de compra/restauración de la interfaz nativa.

Referencias oficiales revisadas el 13/10/2026:

- [Catálogo de derechos](https://www.revenuecat.com/docs/getting-started/entitlements).
- [Ofertas y paquetes](https://www.revenuecat.com/docs/offerings/overview).
- [Configuración e identidad del SDK](https://www.revenuecat.com/docs/getting-started/configuring-sdk).
- [Eventos autenticados y duplicados](https://www.revenuecat.com/docs/integrations/webhooks).
- [Restauración y asociación de cuentas](https://www.revenuecat.com/docs/projects/restore-behavior).

### Conexión posterior de tiendas y venta real

- Cuentas de Play Console y App Store Connect, acuerdos e información comercial,
  bancaria y fiscal que soliciten las tiendas.
- Dos modalidades de suscripción con precios y disponibilidad.
- Cuenta/proyecto RevenueCat, conexión a tiendas y un acceso Pro
  común a ambas modalidades.

Flutter/Supabase, recepción de eventos y pruebas serán el trabajo técnico
siguiente. No hacen falta datos bancarios ni claves privadas en el chat. Los
secretos del proveedor van en backend/configuración segura, no en el repositorio
ni en Flutter.

Referencias oficiales consultadas el 10/10/2026:

- [RevenueCat para Flutter](https://www.revenuecat.com/docs/getting-started/installation/flutter).
- [Derechos de RevenueCat](https://www.revenuecat.com/docs/getting-started/entitlements).
- [Configurar compras en App Store Connect](https://developer.apple.com/help/app-store-connect/configure-in-app-purchase-settings/overview-for-configuring-in-app-purchases/).
- [Acuerdos de App Store Connect](https://developer.apple.com/help/app-store-connect/manage-agreements/sign-and-update-agreements/).
- [Suscripciones en Google Play](https://support.google.com/googleplay/android-developer/answer/140504?hl=es).

## Verificación de la integración preparada · COM-013 · 13/10/2026

Análisis limpio y batería completa de raíz con **766 pruebas correctas**, además
de la omisión web existente. Se comprueban confirmación exclusiva de servidor,
cancelación, compra pendiente, fallo de confirmación, no repetición del recibo
activo y cambio de cuenta en la oferta y Mi suscripción. Restaurar sin compras
vigentes conserva la posibilidad de suscribirse. La preparación también vuelve
a comprobar el acceso al cambiar de identidad.

Dieciocho pruebas de funciones correctas; `deno check`, formato y lint limpios
para ambas entradas, código compartido y pruebas. Android debug y web compilan.
Android emite avisos del toolchain XML/Java; no impiden la compilación.
Los mínimos iOS/SPM son compatibles por inspección, pero no se ha compilado iOS
desde Windows. El SDK añade una sola dependencia resuelta; admin y paquetes
compartidos no consumen este paquete y no se modifican.

Antes del despliegue de COM-014: 138 migraciones aplicadas y solo la nueva `20261013000000` local
pendiente. Dos ejecuciones SQL correctas combinan su esquema y las pruebas
`revenuecat_pro_reconciliation.sql` y `pro_access_and_free_quotas.sql` dentro de
transacciones que terminan en ROLLBACK. Se verifican permisos, aislamiento,
idempotencia, instantáneas antiguas, vigencia, cuotas y fuentes independientes.
La consulta posterior confirma ausencia de la tabla nueva y cero usuarios de
los fixtures. En esa comprobación aún no se había desplegado ni activado la
integración. COM-014 acredita después 139 migraciones coincidentes, repite
ambas pruebas con ROLLBACK y verifica el webhook y el estado canónico real.

Capturas de widgets reales revisadas a 390 y 320 px, con precios USD ficticios,
sin desbordamientos, en `build/visual-atlas-20261007/raw/` con prefijo
`build_purchases_review_capture_test_dart`. Conservan marca, tarjetas y moneda
del catálogo; no acreditan cuenta autenticada, SDK real ni compra del proveedor.
Estas capturas se realizan antes de configurar el catálogo EUR y el backend
de COM-014. La aceptación nativa completa sigue pendiente en este bloque.

## Verificación de interfaz · COM-009

Verificado el 10/10/2026: análisis de raíz limpio y batería completa con 742
pruebas correctas y la omisión web existente. Las regresiones distinguen la
oferta Free del acceso Pro, verifican que Mi suscripción no ofrezca comprar a
Pro, el retorno a la preparación y carga/error/reintento sin suponer Free.
Captura real de la oferta de una cuenta Pro revisada a 390 px en
`build/performance_v2_review/pro-oferta-cuenta-activa.png`, con datos ficticios;
no acredita inicio de sesión real ni dispositivos físicos. Admin, migraciones,
derechos, cuotas, dependencias y producción permanecen sin cambios en COM-009.

## Verificación de derechos · COM-008

Verificado el 10/10/2026 contra EntrenaOP Dev: 138 migraciones locales/remotas
coincidentes, incluidas `20261010000000`, `20261010001000`, `20261010002000`
y `20261010003000`.
La configuración de gestión manual se habilita solo en ese proyecto mediante una
operación de confianza. La cuenta indicada por Javier recibe el acceso temporal;
ninguna prueba SQL deja usuarios, recursos o concesiones de sus fixtures.

`flutter analyze --no-pub` limpio en raíz y admin. Baterías completas: 737
pruebas del deportista y 94 del admin correctas, con una omisión web existente
en cada una. Se comprueban acceso Free/Pro, carga/error/reintento, rechazo de
vigencia inválida, navegación contextual, borradores preservados al rechazar
cuotas, búsqueda administrativa, concesión/retirada y cambio de cuenta buscada.
Capturas reales de Mi suscripción Free y Pro en `build/performance_v2_review/`
revisadas, sin desbordamientos. No acreditan dispositivos físicos o compras.

Dieciséis pruebas SQL transaccionales con `ROLLBACK` correctas: la nueva
`pro_access_and_free_quotas.sql`, trece regresiones de programas adaptativos,
seguridad, semanas, revisiones y carrera, y los smoke tests de edición de
ejercicios propios y borradores oficiales. Los fixtures deportivos incluyen
derechos temporales de confianza dentro de su transacción para mantener sus
contratos; la prueba comercial ejercita Free, Pro y caducidad sin ese supuesto.
Se verifican RLS, ausencia de autoasignación, cuotas 8/4, revisiones sin otra
plaza, propiedad antes de Pro, contenido oficial excluido y datos conservados.
El ensayo de continuidad compara el programa antes/después de caducar, comprueba
que no cambian decisiones ni intención automática, recupera el acceso y mantiene
los estados terminado y pausado por el usuario sin sustituir su motivo.
Producción, dependencias y paquetes compartidos no se modifican.

## Verificación anterior · COM-006

Verificado el 10/10/2026: `flutter analyze --no-pub` limpio; 53 pruebas
relacionadas y 726 completas correctas, con la omisión web existente. Incluye
regresión del router real desde preparación a oferta y vuelta, ausencia de
acciones de compra/restauración, cambio de modalidad, ejemplo/origen y pantallas
a 320 px con texto doble. Capturas de widgets reales en
`build/performance_v2_review/pro-*.png` revisadas; son recursos de build, no
datos de usuarios ni nuevos assets de producto. No acredita pruebas de tienda,
dispositivos físicos o derechos de servidor. No se modifica Supabase,
producción, admin, paquetes compartidos ni dependencias.
