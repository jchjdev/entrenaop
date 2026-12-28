# Contrato comercial profesional · propuesta para el punto 14

## Contratación de prueba

Trainer presenta la oferta seleccionada, las condiciones y el modelo de
encargo antes de abrir o reanudar un pago de prueba. Ambas casillas empiezan
vacías. El servidor comprueba cuenta, segundo factor y versiones vigentes
antes de preparar el pedido. Conserva oferta, cuenta, versiones y fecha del
primer acuerdo para cada combinación de pedido y documentos. Los textos
de ensayo proceden de las condiciones generales, suscripciones y privacidad
profesional del borrador web. Para futuras revisiones se insertarán
versiones nuevas conservando las anteriores. Esta comprobación se aplica
al inicio del pago. Los cambios de plan y el portal siguen su flujo propio.

En «Contratos y desistimiento» se consultan los documentos actuales y los
registros propios. Un pedido con justificante de pago, incluso anterior a
esta función, permite presentar una declaración con nombre y confirmación
expresa. Se admite para revisión sin prejuzgar plazos o condición de consumidor.
Repetirla conserva la referencia y fecha originales. Se puede descargar
una copia CSV o copiar el texto si el dispositivo carece de descarga.

En Admin, Cuentas y Pro permite revisar solicitudes con permiso de gestión
de Pro. Marcar revisada solo registra la revisión y retira la solicitud de
pendientes. La resolución, la comunicación al interesado, la cancelación
y el reembolso son operaciones independientes.

Antes de vender quedan la formalización e identificación de las partes,
la ficha de tratamiento con proveedores, transferencias y plazos reales,
la revisión de cambios de plan y la entrega acreditable en soporte duradero
del contrato y del acuse. El ensayo no envía correo. Las copias vinculadas
a la cuenta se eliminan con la baja. Hay que definir el archivo y la
conservación de las pruebas comerciales antes de activar cobros reales.

La preparación de fiscalidad y condiciones de venta continúa en el
[borrador comercial de lanzamiento](COMMERCIAL_LAUNCH_READINESS.md).

## Renovación y contracargos en Stripe Sandbox · 23/12/2026

El reloj de prueba `clock_1UpvnYPhGz4xntMQqodtekO5` se inicia el 23/11/2026
a las 19:00 UTC. Se contrata Completo de diez plazas por 35,90 EUR/mes
mediante Checkout y una cuenta ficticia con MFA. El pedido `5a0776c9` recibe
un recibo con vencimiento 23/12 a las 19:00 UTC. Se sustituye el método de
pago por la tarjeta de rechazo tras vinculación y se avanza el reloj al
23/12 a las 20:05 UTC. Stripe crea la factura ordinaria `in_1UpvrEPhGz4xntMQStW4U3eg`,
por 35,90 EUR y sin abono; Dev queda `past_due`, con un recibo, el horizonte
original vencido y sin Pro. El reintento de esa misma factura con tarjeta de
prueba de contracargo por servicio no recibido acredita dos recibos en total
y el nuevo horizonte del 23/01/2027 a las 19:00 UTC.

Se incorporan los cinco avisos firmados `charge.dispute.*` al destino de Dev.
El adaptador reutiliza la lectura canónica de cargo, InvoicePayment y factura
también utilizada por devoluciones. El servidor guarda el estado y la última
observación del contracargo en tablas privadas. Una disputa íntegra sobre una
factura ordinaria vigente suspende temporalmente su periodo; si la pierde
EntrenaOP, se mantiene la suspensión. Si la gana, se recupera exclusivamente
el horizonte originalmente pagado que aún esté vigente, respetando devoluciones
y periodos posteriores. Avisos de riesgo, ajustes parciales e históricos y
prorrateos quedan registrados para revisión sin suspender otra cobertura.
Se conserva el historial de pago, los vínculos de alumnos y fuentes de Pro
independientes. El estado de la cuenta distingue «Pago en disputa» y mantiene
el portal. Todo ello se aplica en el servidor, fuera de Flutter.

Resultados reales de Sandbox y Dev:

- `5a0776c9`: contracargo de 35,90 EUR sobre la factura de renovación;
  `needs_response`, dos recibos, acceso suspendido y horizonte retenido.
  Tras `winning_evidence`, Stripe y Dev registran `won`; se recupera Pro
  hasta el 23/01 a las 19:00 UTC, sin recibos duplicados ni horizonte retenido.
  Cinco avisos del contracargo completados en Dev.
- `1e10a98a`: nuevo Checkout de Completo de diez plazas; Stripe genera otro
  contracargo íntegro de 35,90 EUR. Tras `losing_evidence`, Dev registra
  `lost`, un recibo, suspensión de Pro y horizonte original conservado.
  Cuatro avisos del contracargo completados.
- Se cancela la renovación futura de ambas suscripciones ficticias al término
  del periodo. No se modifican cuentas reales ni se habilitan cobros reales.

Migración `20261223201041` aplicada en Dev, historial alineado; contrato SQL
de contracargos (incluye regalos, alumnos, cambios de estado, reintentos,
eventos antiguos, devolución y periodo posterior) y de devolución con ROLLBACK
correctos. Función comercial publicada en Dev, 58 pruebas Node y análisis
Trainer limpio con 475 pruebas Flutter correctas. La regla de contracargo es
un criterio del ensayo; las condiciones de venta, fiscalidad y respuesta
operativa a reclamaciones reales deberán acordarse antes de abrir ventas.

La entrega `invoice.payment_failed` se completa y `invoice.paid` recibe un
503 inicial durante la conciliación concurrente. Se reenvía desde Workbench
el mismo evento `evt_1Upw0wPhGz4xntMQe94BQUuf` y Dev lo confirma el 23/12
a las 20:27:19 UTC. El pedido mantiene dos recibos, diez plazas y Pro hasta
el vencimiento pagado. Los nueve eventos de disputa están completados y ambas
bajas de renovación se concilian. Los contratos adicionales de contratación,
cambios de plan y acceso Pro pasan con ROLLBACK; comprobación TypeScript
estricta e [integración comercial CI](https://github.com/jchjdev/entrenaop/actions/runs/51430422243)
correctas. Revisión `01eb1a24` publicada en Trainer Dev, con la versión
`0.21.2+51`. El [despliegue](https://github.com/jchjdev/entrenaop/actions/runs/51430421512)
supera los reintentos de FTPS; se comprueba por HTTPS el manifiesto, el SHA-256
del JavaScript, las cabeceras y la entrada del panel. Proyecto Dev verificado.

## Catálogo v4 · 23/12/2026

Javier aprueba las tarifas de lanzamiento de los tres planes para preparar
el ensayo. Se crean 95 precios mensuales de Completo en Stripe Sandbox, con
moneda EUR, importe fijo y producto existente; se conservan los otros 289
precios de contratación. La migración `20261223144357` activa los nuevos
precios y retira de nuevas compras las 95 ofertas anteriores de Completo,
conservándolas para suscripciones, pedidos y cambios ya confirmados. La
fiscalidad y las ventas reales siguen pendientes.
[Importes aprobados](TRAINER_PRICING_DRAFT.md#tarifas-aprobadas-para-el-catálogo-de-pruebas-v4--23122026).

Verificación en Dev: 384 ofertas de contratación, 96 por modalidad con
directorio opcional incluido como modalidad propia. Las 95 respuestas de
Stripe y la relectura independiente de su catálogo acreditan producto, importe,
moneda, mensualidad y modo de prueba, sin diferencias.
Una relectura completa de los 496 precios activos de Stripe confirma los 384
identificadores de contratación de Dev, con importe, divisa, periodicidad y
entorno coincidentes.
Catálogo Python (5 pruebas), contrato SQL de las 384 ofertas con ROLLBACK
antes y después de migrar, 53 pruebas del servidor de comercio y migraciones
sin desajustes. Las suscripciones previas conservan sus identificadores.

## Impago, recuperación y devolución de pruebas · 23/12/2026

Se crea una cuenta ficticia con MFA y se contrata desde el flujo real de
Checkout de Dev la nueva oferta Completo de diez plazas por 35,90 EUR/mes.
Stripe rechaza la tarjeta de saldo insuficiente; el pedido `69fb5470` sigue
abierto, sin recibos, cobertura ni Pro. El reintento con tarjeta válida en el
mismo Checkout crea un único recibo, activa exactamente diez plazas y Pro del
preparador. Se comprueba también el precio de Completo de cincuenta plazas
(93,90 EUR) en la página publicada de Trainer.

Se incorpora la conciliación firmada de `charge.refunded` y `refund.*`. El
servidor recupera el cargo, el vínculo InvoicePayment, la factura y todas las
devoluciones, validando comprador, suscripción, moneda, importe y entorno.
Solo suma devoluciones completadas. Una devolución parcial o del prorrateo
se conserva como hecho financiero, sin retirar automáticamente el periodo.
Una devolución íntegra de la factura ordinaria del periodo vigente retira su
cobertura, conserva el recibo y los vínculos históricos, y no puede recuperar
Pro al volver a conciliar esa factura. Un periodo posterior pagado y fuentes
independientes conservan sus derechos. La devolución tampoco cancela por sí
sola la renovación del proveedor; el portal sigue disponible. Criterio del
ensayo, pendiente de concretar condiciones de reembolso y disputas para venta.

Stripe Sandbox devuelve 5 EUR y después 1 EUR sobre la mensualidad ficticia de
Completo de 24,90 EUR del pedido `9c3ab42f`. La lectura real de Refund
carece de `livemode`, a diferencia de Charge e Invoice; se ajusta la validación
del objeto hijo manteniendo la comprobación de entorno en sus recursos padres.
Dev registra los 6 EUR acumulados y ambos Pro siguen vigentes. Al devolver los
18,90 EUR restantes, Dev registra los 24,90 EUR y ambos pierden Pro incluido;
queda el recibo original y el vínculo activo. Las seis entregas de los dos
últimos grupos de avisos se completan. Los tres primeros avisos se contrastan
individualmente con Stripe y se reconcilian otra vez a través del servicio
con la devolución acumulada real de 24,90 EUR. Dev registra nueve avisos
completados, un único ajuste y el acceso retirado. El proveedor aún puede
reintentar el HTTP inicial; su nueva entrega será idempotente.

La migración `20261223150813` mantiene los ajustes en el esquema privado y la
proyección `20261223152622` permite que Trainer indique «Pago devuelto» y
conserve la gestión de suscripción sin ofrecer otro cargo simultáneo. Se añade
el aviso de fracaso asíncrono al destino Dev y se actualiza el texto de Checkout.

En la cuenta nueva de diez plazas queda guardada una tarjeta de rechazo de
renovación. Stripe mantiene la cobertura inicial; cambiar el anclaje en modo
flexible no produjo otra factura de inmediato. El próximo vencimiento de
Stripe es el 23/01/2027. El acceso al panel de simulaciones requiere iniciar
sesión y la operación de avance del reloj no está disponible en el conector
actual. El rechazo de renovación, caducidad y recuperación se ejercitan en
SQL transaccional con ROLLBACK; falta acreditar el aviso real de renovación
en el proveedor. En el pedido ficticio `1936c43e` se confirma una cancelación
programada para el 21/01/2027 a las 13:19:21 UTC, con entrenador y alumno
todavía Pro durante su periodo pagado. No se modifica la cuenta del usuario.

La prueba completa de elegibilidad detecta que las 95 ofertas v4 habían
heredado el valor por defecto de `directory_enabled`. La migración
`20261223153150` y el generador lo corrigen explícitamente. Se repiten con
ROLLBACK las comprobaciones del catálogo y directorio, ambas correctas.
Pasan también los contratos de devolución, Checkout, cambios y Pro por plan.
El análisis de Trainer queda limpio, con 474 pruebas Flutter correctas
(26 de suscripción), 56 pruebas del servidor, comprobación estricta TypeScript
y 5 pruebas del generador de precios.

Publicación: `trainer-commerce` v13 activa en Dev, 355 migraciones sin
desajustes. [Integración comercial](https://github.com/jchjdev/entrenaop/actions/runs/51370171970)
correcta. Trainer `0.21.2+51`, revisión `3594b2ae`, queda publicado y comprobado
por HTTPS con manifiesto de Dev, SHA-256 del JavaScript, entrada y cabeceras.
El [despliegue](https://github.com/jchjdev/entrenaop/actions/runs/51370171899)
necesitó reintentar únicamente el job de publicación por un timeout de FTPS;
el paquete validado se conservó.

**Estado vigente · 02/11/2026:** el portal y el servidor ya incorporan contratación
y activación confirmada mediante Checkout/webhook **en pruebas**. El catálogo de
ensayo descrito al final no fija precios de venta. Javier aprueba el catálogo
gradual v3 únicamente para pruebas; cobertura Pro/fiscalidad continúan pendientes
en [el borrador comercial](TRAINER_PRICING_DRAFT.md). Los cambios de plan y cupo
se incorporan al ensayo con las reglas y límites del apartado final. No se activa producción.

**Antecedentes COM-022 · 21–28/10/2026:** se comenzó con núcleo simulado y después
adaptador Stripe, antes de integrar Checkout en portal. Esa descripción histórica
no representa el estado actual ni una aprobación de tarifas definitivas.

## Catálogo por unidades · 02/11/2026

Oferta fija mensual por cada cupo de 5 a 100, con descuentos marginales desde
11/21/36/51/76. Se mantienen cuatro ofertas originales de cinco y se crean
380 precios nuevos en el sandbox, con las mismas cuatro familias de productos.
La línea Stripe conserva cantidad 1 y precio cerrado; el cliente elige solo
una identidad de oferta y el servidor valida importe, moneda, plazo y cupo.
La capacidad también se muestra expresamente en Checkout.

Las otras 16 ofertas anteriores dejan de poder comprarse por nuevas cuentas
en Dev. Sus filas y sus precios Stripe se conservan para las suscripciones,
pedidos y cambios ya confirmados. Un pedido propio pendiente puede retomarse
con su oferta aunque deje de venderse; la pantalla usa el estado del pedido
autorizado y el servidor mantiene la comprobación de propietario y MFA.
No se reprician contratos ni se otorga Pro/directorio al cambiar el catálogo.

[Fórmula, comparación entre niveles y límites](TRAINER_PRICING_DRAFT.md).
[Exportación de los 96 cupos para la web oculta](commercial/trainer_pricing_sandbox_v3.json).

### Comprobación del catálogo v3 · 02/11/2026

- Leídos los 401 precios activos del sandbox: coinciden los 384 elegidos en
  identificador, producto, importe entero, moneda, mensualidad, uso y modo de
  prueba; los 380 nuevos también en su clave de catálogo. El conector oculta
  los metadatos de los precios y no se usa su lectura como acreditación.
- Dev `sxbxfjqgoddzhtcyhalw`: migración `20261102104303` y Edge `trainer-commerce`
  v8 activa. El cambio de catálogo no escribe pedidos, contratos ni regalos.
- Trainer: análisis limpio y 439 pruebas. Servidor: 53 pruebas y comprobación
  TypeScript estricta. Curva/generador: cinco pruebas con las 96 cantidades,
  puntos de frontera, monotonicidad, suplemento constante y mapeos inválidos.
- SQL transaccional: catálogo por unidades, catálogo/calentamientos (384 ofertas),
  cambios de plan, Checkout, suspensión, estado web y vínculos, todos con ROLLBACK.
  Antes de aplicar se prueba además el catálogo completo dentro de una transacción
  descartada. Una compra propia retirada conserva precio/cupo y es idempotente;
  otra cuenta no puede comprar esa oferta ni leer el pedido ajeno.
- La aceptación manual de una compra nueva de siete plazas y sus posteriores
  cambios sigue pendiente; estas verificaciones no equivalen a ese pago real de
  sandbox. Producción y cobros reales permanecen sin activar.

**Entrega verificada:** revisión `6cc21fcbfacf16251f7dc958aa767d918cd338e8`
guardada en main. [Integración comercial](https://github.com/jchjdev/entrenaop/actions/runs/41431726785)
y [publicación automática de Trainer](https://github.com/jchjdev/entrenaop/actions/runs/41431726692)
terminan correctamente. HTTPS acredita esa revisión, recursos, hashes, cabeceras
y conexión exclusiva a Dev. Comprobación visual del portal: entrada directa de
siete plazas muestra 14,90/22,30/27,70 EUR; el acceso rápido de 35 muestra
34,90/46,40/57,40 EUR. Se conserva la suscripción activa de cinco; no se inicia
otra compra ni se confirma un cambio durante esta comprobación.

### Visibilidad y ampliación guiada · 02/11/2026

Javier señala que Completo/5 → Profesional/50 aparece como un cambio mayor,
pero no permite pagar ni incorporar esas plazas inmediatamente. Se conserva
la regla acordada: perder nivel/prestaciones difiere el cambio completo hasta
renovar. La pantalla debe decir expresamente que ahora no se paga y que se
conservan las plazas del contrato actual; no confundir el futuro cupo con el vigente.

Cuando existe oferta de ampliación del **mismo nivel y prestaciones**, con cuota
superior, el cambio programado ofrece «Ampliar plazas ahora». Un diálogo muestra
la oferta, cuota mensual y consecuencia de anular la bajada ya programada. Solo
al aceptar se anula el cambio pendiente y se solicita la revisión de ampliación;
ese paso no confirma ni cobra. El importe proporcional viene del servidor/Stripe
y requiere otra confirmación explícita. Tras pagar se puede volver a programar
la bajada para renovar, conservando ya las nuevas plazas durante el periodo actual.
No implementa una transición mixta automática ni modifica las reglas de cobro.

Se verifica MFA antes de anular y se vuelve a comprobar la identidad de la oferta
actual antes de solicitar otra revisión. Si la renovación ha ocurrido o cambia
la suscripción, se pide revisar el estado. Si falla Stripe tras anular, se informa
de que se anuló el cambio anterior, sin confirmar cargos ni retirar acceso. Una
respuesta incierta se concilia con el estado del servidor; no se confirma sola.
Las facturas pendientes disponen de «Pagar diferencia en Stripe» con destino validado.

«Plan y facturación» tiene entrada directa en el lateral y tarjeta con botón
principal al principio de Mi cuenta. Sigue accesible si falla la consulta del
acceso profesional. La información de acceso/cupo y la seguridad permanecen separadas.

Verificación del ajuste: análisis Trainer sin incidencias y 443 pruebas completas.
Las regresiones comprueban cerrar el diálogo sin cambios, anular/revisar sin
confirmar cobro, conservar cupo elegido si falla la revisión, detenerse si cambia
la suscripción al anular y mantener facturación accesible ante un error de acceso.
No se añaden migraciones ni cambios de servidor o ADMIN.

**Publicación y comprobación visual:** revisión `604ff3e476e871cadac42a80c0de6ed65f994b77`
publicada por [Trainer Dev](https://github.com/jchjdev/entrenaop/actions/runs/41435245437),
con validación/despliegue correctos y HTTPS contrastado contra Dev. Mi cuenta
presenta la tarjeta principal de facturación y abre la suscripción. En el caso
Completo/5 → Profesional/50 se comprueban el aviso de cinco plazas actuales, la
oferta Completo/50 a 67,90 EUR y su diálogo previo. Se cierra con «Conservar cambio
programado»: el plan Completo/5 y el cambio Profesional/50 a 53,90 EUR para el
30/11 siguen intactos. No se anula el cambio ni se confirma un pago en esta revisión.

### Regalos con ficha opcional en la app · 02/11/2026

Javier confirma que ADMIN debe elegir al regalar Trainer si incluye permiso
para publicar ficha dentro de la app. La casilla comparte la vigencia de la
fuente manual: retirar solo esa prestación conserva las herramientas; retirar
el regalo conserva los permisos que procedan de una suscripción pagada o del
piloto. Se mantiene el permiso individual previo de Ervi, sin convertirlo en
una concesión manual nueva. La publicación sigue siendo decisión del propietario,
con foto, consentimiento por canal y moderación. El regalo no incluye presencia
web, Pro personal ni algoritmo.

`manual_directory_enabled` se incorpora a la fuente manual existente. La
elegibilidad comprueba acceso efectivo, suspensión, configuración manual y
vigencia del regalo. Una RPC administrativa nueva guarda herramientas y ficha
en la misma transacción, con bloqueo, revisión, reintento estable y auditoría.
La RPC anterior delega en el mismo núcleo y conserva la selección existente;
no borra ni añade publicidad por omitir un parámetro. El estado administrativo
distingue ficha por pago, regalo o piloto, para que una casilla desmarcada no
oculte por qué puede publicar quien tiene otra fuente vigente.

ADMIN incorpora la casilla «Incluir ficha en el directorio de la app» y su
confirmación, reutilizando la ficha de acceso profesional. Versión de la app
administrativa `0.2.0+2`. Desarrollo y despliegue limitados a Dev; sin nuevos
cargos, cambios en Stripe o publicaciones automáticas de perfiles.

Validación aislada del 02/11/2026: análisis sin incidencias de deportista, ADMIN y
Trainer; baterías completas con 1.710, 370 y 444 pruebas superadas,
respectivamente, y 26 del paquete profesional. Renderización de la nueva casilla
en los dos temas. Migración `20261102201520` aplicada exclusivamente en Dev;
contratos transaccionales de regalo, acceso, suspensión, contratación,
directorio, piloto, cobertura pagada y contactos superados. El contrato nuevo
también pasa con el esquema de provincia/isla del otro bloque, sin incorporar
sus cambios a esta entrega. No hay avisos nuevos de seguridad frente a la
comprobación previa.

Publicación completada y verificada el 03/11/2026: ADMIN y Trainer Dev sirven
la revisión `ce1f27407477fdf8ac532d633d3873d3334bd2bc`, ambos con versión
`0.2.0+2` bajo su ruta de recursos activa. La comprobación HTTPS contrasta
entorno, proyecto Dev, manifiesto, arranque, hash del compilado y cabeceras;
el compilado de ADMIN incluye la nueva RPC y el campo del permiso manual.
La API pública rechaza una petición anónima a esa RPC con `401/42501`.
Los cambios de ubicación se conservan en su commit separado `864aa4e1`.

Las tres comprobaciones de GitHub terminan correctamente:
[ADMIN Dev](https://github.com/jchjdev/entrenaop/actions/runs/41541658068),
[Trainer Dev](https://github.com/jchjdev/entrenaop/actions/runs/41541658189) e
[integración de Salud](https://github.com/jchjdev/entrenaop/actions/runs/41541658272).
La conservación de compilados de ADMIN necesitó un reintento por un fallo
temporal de transporte al leer el manifiesto; terminó correctamente sin
cambiar código ni volver a publicar la aplicación. No se concedieron regalos
ni se modificaron fichas reales durante estas comprobaciones.

### Ficha incluida en la suscripción pagada · 02/11/2026

La prueba posterior de Javier confirma que Completo/50 está pagado pero la
ficha queda inelegible: el catálogo mantiene `directory_enabled=false` y la
consulta del directorio usa `offer_id`, aunque los cupos ya utilizan la oferta
vigente. Se conecta en Dev la prestación acordada, sin otro cobro: Profesional
y Completo incluyen ficha; Básico requiere su opción adicional.

`20261102160609_trainer_directory_paid_plan_access` configura esa prestación
en las ofertas de ensayo y hace que `commercial_eligible` lea
`coalesce(current_offer_id,offer_id)`. Mantiene acceso profesional habilitado y
periodo pagado vigente. No cambia importes, identidad de precios, recibos,
compra inicial, Pro, algoritmo ni concesiones de ADMIN. Un pago pendiente no
concede publicidad; una bajada futura conserva el plan vigente hasta renovar.
El piloto individual sigue siendo independiente. La foto, consentimiento,
canal, publicación voluntaria y moderación conservan sus controles existentes.
El catálogo informa a Trainer de `directory_enabled` para no presentar esta
prestación como pendiente cuando el servidor ya la ha habilitado.

Análisis de Trainer limpio y 444 pruebas correctas. El contrato SQL nuevo y los
cinco de directorio, piloto, contactos, contratación y cambios de plan pasan
con ROLLBACK antes del despliegue; el nuevo vuelve a pasar tras aplicar solo en
Dev. El asesor de seguridad no añade hallazgos a los existentes. La cuenta
probada conserva Completo/50, foto y borrador; el servidor confirma elegibilidad
verdadera. No se publica su ficha en nombre del propietario.
Historial Dev cotejado: 280 migraciones coincidentes. La comprobación visual de
la cuenta muestra `Publicar ficha` y `Guardar ficha` habilitados, con foto y
borrador conservados. Captura local ignorada:
`build/trainer-pricing-review/directory-paid-profile-ready.jpg`.
Trainer Dev publicado en `27a95a4cb05a82bc1ada8ceb5a2bd193cdc6dd22`
([flujo correcto](https://github.com/jchjdev/entrenaop/actions/runs/41481160957)),
con revisión, entorno Dev, recursos, hash y cabeceras verificados por HTTPS.
La página de suscripción conserva Completo/50 y la bajada programada a Básico
con directorio/50 a 45,80 EUR desde el 30/11, sin cancelar ni confirmar nuevos
pagos en esta tarea.

### Perfil visible y confirmación de cobro · 02/11/2026

Javier señala que «Directorio en Básico» no explica el beneficio. El control pasa
a decir «Aparecer como preparador en la app», con el suplemento mensual y una
explicación: posibles alumnos podrán encontrar el perfil y contactar con el
preparador; publicar la ficha es voluntario. La vinculación automática de esta
visibilidad a la suscripción sigue pendiente y se declara en el texto del ensayo.
Se mantiene `directory_option` como contrato interno, sin cambiar productos,
precios, cupos, concesiones ni condiciones de publicación.

Se explica antes de confirmar una ampliación que Stripe puede intentar cobrar
la diferencia con el medio guardado; solo se ofrece completar el pago fuera si
requiere intervención. La confirmación vuelve al inicio para mostrar el resultado
y el cupo vigente. No se fuerza otro Checkout ni se genera otro cobro.

**Comprobación de la prueba realizada por Javier:** servidor Dev acredita el
cambio a Completo/50, cuota 67,90 EUR, cupo efectivo 50 y vigencia hasta 30/11.
La factura canónica del sandbox confirma actualización de suscripción,
`charge_automatically`, estado pagado, 40,57 EUR satisfechos y saldo pendiente
cero, con `livemode=false`. La anterior bajada programada a Profesional/50 está
anulada. Esto acredita la ampliación inmediata positiva con método existente;
no acredita cobros reales ni los recorridos de rechazo/autenticación adicional.

**Entrega verificada:** Trainer Dev sirve la revisión conjunta
`331ccab407c161700f0e6e7c7222de05c1e4af95`
([publicación correcta](https://github.com/jchjdev/entrenaop/actions/runs/41445403053)).
Comprobados por HTTPS entorno `development`, proyecto `sxbxfjqgoddzhtcyhalw`,
recursos, hash y cabeceras. En navegador se ve la nueva explicación y la cuenta
conserva Completo/50; la propuesta de bajada a Básico/50 sigue solo revisada.
No se confirma ni anula otra operación durante esta inspección.
Análisis de Trainer limpio y 443 pruebas correctas; el proceso conjunto también
valida la aplicación del deportista y ADMIN. La protección frente a un `main`
avanzado se mantiene intacta y la revisión publicada conserva ambos trabajos.
Captura local ignorada: `build/trainer-pricing-review/public-profile-copy.jpg`.

## 1. Base vigente y propuesta principal

### Posibles niveles comerciales · propuesta del 28/10/2026

**Directorio · TRN-040 · acuerdo del 31/10/2026:** Javier confirma publicidad
voluntaria incluida en Profesional y Completo, y complemento opcional pagado
para Básico. Sustituye la exclusión absoluta del Básico del 30/10. No aprueba por
ello precios, cupos ni las prestaciones completas de esos niveles. La compra no
publica la ficha: siguen siendo necesarios consentimiento por canal y controles
del directorio. La ficha se ocultará al perder elegibilidad; la fecha efectiva
del cambio y restauración siguen pendientes. Cancelar conserva el periodo pagado.
Regalos y gestión de ADMIN siguen separados del pago; regalar herramientas no
concede automáticamente publicidad. El ensayo temporal del directorio conserva
su contrato específico. [Importes y cupos propuestos](TRAINER_PRICING_DRAFT.md).
[Diseño futuro y límites](TRAINER_PLATFORM.md#concreción-del-30102026--pendiente-de-implementación).

Javier plantea conservar el cupo de alumnos y diferenciar tres niveles: gestión
profesional; algoritmo para el preparador y sus alumnos, con Pro personal del
preparador; y un nivel que incluya además Pro para los alumnos. Son ideas para
evaluar, no planes aprobados ni derechos implementados. No se fijan precios,
suplementos, cantidades ni cuotas de generación por esta conversación.

La evaluación debe distinguir usar el algoritmo como herramienta del preparador
para revisar y asignar una propuesta, de conceder al alumno generación autónoma
y todo Pro. El servicio básico sigue incluyendo recibir y ejecutar lo pautado
sin compra adicional. El algoritmo profesional requiere concretar revisión,
versionado y convivencia con otras planificaciones antes de habilitarlo.

Una futura concesión Pro incluida debe conservar su origen y vigencia por
servicio/plan, sin sobrescribir compras personales u otras concesiones. Antes
de implementarla hay que acordar qué ocurre al terminar el vínculo o cambiar
de plan, cómo evitar pagos personales duplicados y qué alumnos cubre el cupo.
Ninguna de estas propuestas concede permisos administrativos ni elimina
cuotas de recursos. La cancelación conserva el historial conforme al contrato
vigente; no se acuerda aquí una nueva política de acceso posterior.

Se conserva lo acordado en [TRAINER_PAYMENTS.md](TRAINER_PAYMENTS.md) y
[TRAINER_PLATFORM.md](TRAINER_PLATFORM.md): el preparador paga a EntrenaOP por
herramientas/cupo y el alumno paga al preparador por su servicio. Pro personal,
acceso profesional, capacidad, vínculo deportivo y pago son conceptos distintos.
Los alumnos consumen sus asignaciones sin comprar otro Pro y sin ampliar sus
cuotas personales.

**Recomendación:** Stripe Billing para facturar el acceso profesional y Stripe
Connect para que cada preparador cobre directamente a sus alumnos mediante
Checkout alojado. Es una recomendación, no una elección ya confirmada por Javier.
Stripe documenta ambos flujos de suscripción en Connect y un modelo SaaS con
cobros directos de cada negocio a sus clientes.
[Suscripciones Connect](https://docs.stripe.com/connect/subscriptions),
[modelo SaaS](https://docs.stripe.com/connect/saas).

La propuesta se centra en cuentas conectadas con Dashboard completo, cobros
directos y modalidad en la que Stripe gestiona las tarifas de procesamiento del
preparador. Evita diseñar ahora una cartera de fondos de EntrenaOP y transferencias
propias a entrenadores. Es una decisión de diseño propuesta, no una garantía de
ausencia de costes o responsabilidades. Las opciones de Dashboard, pagador de
tarifas y gestión de pérdidas son configuración explícita de Connect.
[Configuración oficial](https://docs.stripe.com/connect/saas/tasks/create).

Stripe incluye España entre sus países admitidos; esto no acredita que haya
aceptado a EntrenaOP o a un preparador concreto ni que todas las capacidades
estén habilitadas para ellos.
[Disponibilidad](https://stripe.com/global).

La página española de Connect distingue tarifas gestionadas por Stripe de las
gestionadas por la plataforma; Billing y procesamiento tienen sus propios costes.
Antes de activar debe calcularse el coste conjunto de la configuración elegida.
Este contrato no importa tarifas de Harbiz, no fija nuestros precios y no supone
que una comisión propia sea cero por estar aún sin decidir.
[Connect España](https://stripe.com/es/connect/pricing),
[Billing España](https://stripe.com/es/billing/pricing).

## 2. Dos circuitos, con identidades y contabilidad separadas

Los identificadores siguientes son vocabulario propuesto, no tablas ni RPC ya
publicadas. «EntrenaOP cobra al preparador» indica quién vende; el flujo de dinero
va del preparador a EntrenaOP.

| Contrato | `platform_access` | `coach_service` |
| --- | --- | --- |
| Vendedor / receptor | EntrenaOP | Preparador dueño de su cuenta conectada |
| Pagador | Preparador | Alumno |
| Objeto contratado | Herramientas y capacidad profesional | Servicio concreto del preparador |
| Cuenta del proveedor | Cuenta de la plataforma | Cuenta conectada del preparador |
| Catálogo | Planes versionados autorizados por EntrenaOP | Ofertas versionadas del preparador, autorizadas para su propio servicio |
| Capacidad o derechos | Solo una política profesional aprobada podría derivarlos | No concede Pro, ADMIN, cupos ni acepta una invitación deportiva |
| Reintegros/incidencias | Asociados a la venta de EntrenaOP | Asociados a la venta del preparador |

Para el acceso profesional se propone un plan de capacidad fija con cantidad
uno, no facturación por cada alumno añadido. `client_capacity` es un atributo del
plan, independiente de los clientes activos; 5, 7 y 100 siguen siendo ejemplos,
no planes aprobados. Los cambios de uso no crean cargos automáticamente.

En el servicio al alumno se propone una oferta recurrente de servicio, con
periodicidad, precio, moneda, condiciones y versión aceptada. El proveedor admite
suscripciones en la cuenta conectada; en cobros directos los objetos de pago
pertenecen a esa cuenta y se consultan con ese contexto, no desde el de la
plataforma.
[Suscripciones por cuenta](https://docs.stripe.com/connect/subscriptions),
[alcance de cobros directos](https://docs.stripe.com/connect/direct-charges?platform=web&ui=stripe-hosted).

Un preparador necesita una referencia de comprador de herramientas en la
plataforma y una de cuenta que cobra a alumnos. El adaptador puede implementar
el comprador mediante `Customer` o la configuración de cliente de Accounts v2,
pero el dominio no confunde ambas funciones. Cada alumno tiene una referencia
de comprador acotada a la cuenta conectada correspondiente; no se reutilizan
credenciales ni IDs de otra cuenta por coincidir su email.

## 3. Recorridos propuestos

### Acceso y capacidad profesional

1. El preparador autenticado/MFA consulta un catálogo habilitado para el entorno.
2. El servidor resuelve su identidad y la versión del plan; ignora importes,
   capacidad o IDs de proveedor elegidos libremente por el cliente.
3. Se registra una orden de compra y se crea Checkout con la cuenta plataforma.
   No permitir una segunda suscripción concurrente para el mismo contrato; un
   cambio de plan requiere una orden de modificación identificada.
4. La vuelta de Checkout muestra «pendiente de confirmación» o el estado ya
   conciliado. No concede acceso por parámetros de la URL.
5. El servidor recupera factura, suscripción, líneas y estado canónico; registra
   cobertura verificada. Solo una política comercial aprobada puede proponer
   el acceso/cupo efectivo, preservando las concesiones manuales existentes.

El retorno del navegador puede faltar aunque se haya pagado; Stripe exige
webhooks para el cumplimiento automático de suscripciones. Usamos el retorno
solo para consultar o solicitar la misma conciliación autenticada.
[Confirmación de Checkout](https://docs.stripe.com/checkout/fulfillment?payment-ui=stripe-hosted).

### Cobro del servicio del preparador

1. Cuando se autorice el alta externa, el preparador realiza el onboarding alojado
   por Stripe. La propuesta evita recoger en nuestras pantallas documentación
   bancaria/de identidad. El retorno del onboarding tampoco acredita su finalización;
   hay que consultar requisitos y capacidades.
   [Onboarding oficial](https://docs.stripe.com/connect/hosted-onboarding).
2. El servidor vincula la cuenta externa al preparador correcto y verifica su
   capacidad para cobrar. Las capacidades de cobrar y recibir liquidaciones se
   conservan por separado; la política de habilitación debe decidir ambas.
3. El preparador ofrece el servicio a un alumno identificado de su relación;
   el alumno acepta sus condiciones y abre Checkout del vendedor correcto.
   No se cobra por aceptar la invitación existente ni se autoriza un cargo por
   el mero hecho de asignar un entrenamiento.
4. La orden y la aceptación del servicio quedan asociadas a esa relación/etapa.
   El cobro se concilia en la cuenta conectada. Las ofertas y cobros anteriores
   no cambian al editar después el precio del servicio.
5. La ficha muestra lo abonado y el periodo cubierto, separado del estado del
   vínculo. Una factura pendiente o una devolución no finaliza automáticamente
   la relación ni retira pautas mientras no exista una política aprobada.

Stripe recomienda cobros directos para cuentas con Dashboard completo y permite
Checkout alojado para ese flujo. El objetivo es que el alumno pague al negocio
del preparador, sin que EntrenaOP simule cobrar y repartir fondos después.
[Cobro directo alojado](https://docs.stripe.com/connect/direct-charges?platform=web&ui=stripe-hosted).

## 4. Estados independientes y reglas de cobertura

| Agregado propuesto | Estados o datos | Regla |
| --- | --- | --- |
| Conexión de cobros | `not_configured`, `onboarding_required`, `verification_pending`, `ready`, `restricted`, `disconnected`, `unknown`; capacidades y motivos aparte | Solo el adaptador tras consulta canónica informa capacidades; `unknown` no habilita cobros nuevos. |
| Orden propia | `prepared`, `submitted`, `requires_action`, `provider_pending`, `completed`, `expired`, `failed`, `uncertain` | Estado de nuestra operación, no estado de suscripción ni permiso. `uncertain` exige recuperar, no cobrar de nuevo. |
| Suscripción externa | Estado bruto y normalizado: `trialing`, `incomplete`, `incomplete_expired`, `active`, `past_due`, `unpaid`, `paused`, `canceled`; valor desconocido se conserva | No copiar directamente su estado a `trainer_access.enabled` ni al vínculo. |
| Documento de cobro | Factura, líneas, moneda, importes, vencimiento, pagos e intervalo de servicio | Una factura no es cada intento de tarjeta. Reintentos no duplican el periodo facturado. |
| Ajustes | Devolución parcial/total y disputa, cada una con estado propio | No borrar el pago anterior ni transformar una devolución en cancelación de suscripción. |
| Cobertura | Intervalos verificados y evidencia; política/versiones aplicadas | Separar dinero pagado, saldo/crédito, promociones aprobadas, gratuidad y ensayo. |
| Acceso profesional | Fuentes manuales y comerciales independientes, resolución vigente | La proyección efectiva sigue en servidor y mantiene su control de revisión/cupo. |

Stripe diferencia suscripción, factura y pago. Un estado `active` no demuestra
que todas las facturas estén pagadas; también existen métodos de confirmación
diferida. Cancelación programada, cancelación efectiva y pausa de cobro tampoco
son una sola situación. El adaptador conserva estos hechos sin inventar vigencias.
[Ciclo de suscripciones](https://docs.stripe.com/billing/subscriptions/overview).

La propuesta no usa `current_period_end` de la suscripción como prueba universal
de periodo pagado. Recupera líneas y suscripción en la versión API fijada y usa
el intervalo de servicio de la línea contratada. Los campos de periodo de items
y la factura se interpretan en el adaptador, no mediante rutas JSON asumidas
por las apps.
[Objeto suscripción](https://docs.stripe.com/api/subscriptions/object),
[objeto factura](https://docs.stripe.com/api/invoices/object).

Una factura con importe cero o marcada como pagada fuera del proveedor no prueba
un nuevo ingreso por tarjeta. La cobertura por crédito, cupón, prueba gratuita o
pago externo requiere su evidencia y política aprobada; no se inventa dinero ni
se descarta una gratuidad que posteriormente se apruebe. Importe siempre entero
en unidad menor y moneda explícita; instantes UTC e intervalos `[inicio, fin)`.

## 5. Seguridad, separación y continuidad

- Toda referencia externa se acota por proveedor, entorno, cuenta y tipo de
  objeto. La identidad del usuario viene de la autenticación; metadatos/email
  del evento no constituyen por sí solos la asociación autorizada con EntrenaOP.
  El entorno incluye el namespace de ensayo/sandbox configurado, no solo un
  booleano test/live; una configuración de pruebas ajena no se acepta como Dev.
- Preparador consulta solo cobros de su negocio; alumno, sus documentos y
  aceptación. ADMIN editorial no recibe acceso a finanzas profesionales ni
  historial de alumnos. Soporte comercial exige permiso específico y auditoría;
  el contenido deportivo privado no se abre por ese permiso.
- Mantener facturas/contratos fuera de datos del entrenamiento: no mandar
  molestias, marcas, mensajes ni cuestionarios en metadatos del proveedor.
- Separar origen `manual`, evidencia del proveedor y `simulation`. Un registro
  manual de transferencia/Bizum declara quién lo anotó, cuándo y qué periodo
  dice cubrir; no equivale a conciliación bancaria ni crea un cobro Stripe.
- Cancelar una suscripción no elimina cartera, resultados, versiones o datos.
  Finalizar un vínculo no se traduce por defecto en cancelar o mantener cobros:
  esa decisión comercial es requisito previo al lanzamiento del circuito.

Desconectar Connect no cancela automáticamente las suscripciones que se hayan
creado. Hay que acordar y probar qué se cancela, quién actúa y cómo se conservan
los documentos antes de habilitar desconexión con contratos recurrentes activos.
[Restricciones de Connect](https://docs.stripe.com/connect/subscriptions).

El código actual de acceso profesional utiliza `trainer_access`, revisión y una
operación administrativa manual. Esta propuesta requiere una fuente comercial
separada y un resolutor auditable antes de conectarla al acceso efectivo; el
webhook no debe hacerse pasar por un administrador ni sobrescribir concesiones.
Cómo combinar fuentes concurrentes es decisión pendiente. Si falta la política,
solo se registran hechos y el estado `policy_required`; los accesos vigentes
siguen con su contrato actual.

La reducción de capacidad con más alumnos activos que el nuevo límite produce
una propuesta/conflicto revisable. No se borran alumnos, no se escogen por orden
ni se modifican etapas o pautas. La fecha efectiva, prorrateo y comportamiento
durante el exceso necesitan la política comercial antes de activar el cambio.

## 6. Idempotencia y conciliación implementables

### Órdenes de salida

`CommercialCommand` contiene ID aleatorio de operación, circuito, actor,
vendedor/cuenta, contrato y revisión esperada, oferta/versiones, entorno y hash
canónico del payload. Reintentar lo mismo devuelve el resultado conservado;
mismo ID con otro payload se rechaza. El servidor no admite `amount`, `currency`,
`account`, `capacity` o `application_fee` arbitrarios del cliente.

Registrar orden y outbox en una transacción local; un worker reclama el envío.
La llamada externa ocurre fuera de la transacción de datos y utiliza una clave
idempotente estable derivada de la orden. Su respuesta se vincula y concilia;
crash o timeout deja la orden recuperable. No se promete transacción atómica
entre nuestro servidor y Stripe.

Stripe API v1 conserva respuestas de claves idempotentes durante al menos 24
horas y puede reutilizar una clave después de retirarla; API v2 tiene semántica
distinta para fallos parciales. Nuestro registro no expira con esa ventana.
El adaptador fija versión API y, ante una respuesta incierta antigua, recupera
por referencias/evidencia en vez de enviar otro cargo a ciegas.
[Idempotencia oficial](https://docs.stripe.com/api/idempotent_requests).

### Entrada de eventos y estado canónico

1. Verificar firma sobre el cuerpo original y secreto del endpoint correcto;
   validar entorno, cuenta y versión antes de tratar el evento como confiable.
   En v2, recuperar el recurso cuando el formato de evento lo requiera.
2. Persistir un inbox duradero antes de responder éxito; si falla la persistencia,
   responder error para que la entrega pueda repetirse. Evento repetido aceptado
   no duplica trabajo económico ni concesiones.
3. Resolver la asociación cuenta/objeto desde registros propios. Lo desconocido
   queda en cuarentena operativa, sin vincular a una cuenta por email o metadata.
4. Procesar asíncronamente con serialización por agregado/cuenta y lease con
   generación. Recuperar suscripción/facturas/pagos actuales, no aplicar el
   snapshot tardío del webhook como si fuese el más reciente.
5. Confirmar hechos y proyección de política en transacción local con revisión
   esperada; un worker sin lease vigente no confirma su respuesta tardía.
   Nuevos eventos recibidos durante la consulta provocan otra conciliación.
6. Registrar cursor, paginación, resultado y trabajo pendiente. Reconciliación
   periódica y reintento manual autorizado reparan webhooks ausentes usando
   el mismo camino; un error de red no acredita impago o cancelación.

Stripe puede repetir eventos y entregarlos fuera de orden. `event.created` no
es una versión ni resuelve empates. La firma requiere el cuerpo original y los
secretos de endpoints de prueba y reales son diferentes. Estos hechos motivan
el inbox y la conciliación anterior, que son diseño propuesto de EntrenaOP.
[Webhooks](https://docs.stripe.com/webhooks).

El inbox deduplica `(provider, environment, account_scope, event_id)`. Los hechos
económicos/proyecciones tienen además identidad por objeto/periodo/operación:
dos eventos diferentes sobre la misma factura tampoco la pagan dos veces.
No colapsar todo `(object_id, event_type)` para siempre: perdería actualizaciones
legítimas sucesivas del mismo objeto.

Escuchas separadas para recursos de plataforma y de cuentas conectadas. Un
evento de alumno en Connect nunca renueva el cupo del preparador en la plataforma.
El adaptador normaliza los eventos de Billing, cuenta, reembolso/disputa y
Checkout necesarios, sin suscribirse indiscriminadamente a todo el catálogo.
[Scopes Connect](https://docs.stripe.com/connect/webhooks),
[eventos de suscripción e incidencias](https://docs.stripe.com/billing/subscriptions/webhooks).

## 7. Puertos y datos mínimos para un ensayo

Todos los nombres son propuestos. Son contratos puros sin Flutter, SDK Stripe,
JSON del proveedor, Auth o transporte dentro de las reglas. No se obliga a crear
un paquete o capas adicionales si el módulo existente puede alojarlos con claridad.

```text
CommercialContext(circuit, environment, sellerId, providerAccountRef)
Money(minorUnits, currency)
OfferVersion(id, version, circuit, sellerId, money, interval, capacity?, termsVersion)
CommercialCommand(id, context, contractId, expectedRevision, offerVersion, payloadHash)
ProviderSnapshot(context, objectRef, observedAt, providerApiVersion,
                 subscriptionFacts, invoiceLines, paymentFacts, adjustments, completeness)
PolicyDecision(policyVersion, sourceFacts, proposedAccess?, proposedCapacity?, effectiveAt?, reason)

CommercialProviderPort:
  prepareCheckout(command) -> ProviderCheckoutReference
  readCanonical(context, objectReference) -> ProviderSnapshot
  requestContractChange(command) -> Submitted | RequiresAction | Uncertain

ConnectedMerchantPort:
  readCapabilities(context) -> MerchantCapabilities
  prepareOnboarding(command) -> TemporaryProviderLink

CommercialStorePort:
  recordCommandAndOutbox(command)
  acceptVerifiedEvent(envelope) -> New | AlreadyAccepted
  claimReconciliation(aggregate) -> Lease
  commitFactsAndDecision(lease, expectedRevision, snapshot, decision)

CommercialPolicy:
  evaluate(facts, currentSources, activeClientCount, approvedPolicy, clock)
    -> Unchanged | PolicyRequired | ProposedChange | Conflict
```

El DTO de webhook firmado se verifica en infraestructura antes de llegar al
dominio. `completeness` impide tratar una página parcial como la lista completa
de facturas. `observedAt` sirve para auditoría, no para ordenar versiones del
proveedor. Preservar los IDs de factura, suscripción, línea y pago pertinentes;
no depender exclusivamente del `PaymentIntent` de un ejemplo de API anterior.

## 8. Ensayo local primero; proveedor después

**Primera entrega ejecutable recomendada:** fake determinista del proveedor,
almacén de ensayo separado y pruebas de contrato, con datos sintéticos. Sin
claves, HTTP a Stripe, altas, onboarding real ni concesiones al acceso vigente.
La UI del ensayo, si existe, muestra «Simulación, no cobra ni activa derechos».
Reutilizar el contrato de revisión/cupo como frontera, sin conectarlo todavía.

El fake implementa esos mismos puertos, pero no se acepta como prueba de firma,
TLS, autorizaciones Connect, API real o conciliación bancaria. La configuración
del entorno debe rechazar mezcla de simulación, sandbox y live, incluidos IDs
y eventos; las métricas sintéticas no aparecen como ingresos reales.

En fase posterior autorizada, un sandbox Stripe permite pruebas sin movimiento
real de dinero y las simulaciones de Billing permiten avanzar el tiempo. Esta
documentación solo investiga esas capacidades: no ha creado un sandbox, cuenta
conectada ni reloj de pruebas.
[Sandbox oficial](https://docs.stripe.com/testing-use-cases),
[simulaciones de Billing](https://docs.stripe.com/billing/testing/test-clocks).

| Caso de contrato obligatorio | Resultado esperado |
| --- | --- |
| Retorno Checkout manipulado o sin webhook | No concede derechos; consulta autenticada y conciliación pendiente. |
| Mismo command/ID/payload tras respuesta perdida | Una operación externa y una evidencia; recupera el resultado. |
| Mismo ID, precio/cuenta o payload distinto | Rechazo sin segundo cobro. |
| Dos solicitudes simultáneas del mismo contrato | Una creación o conflicto; no dos suscripciones. |
| Evento repetido, dos eventos para la misma factura, entregas inversas | Mismos hechos finales y una proyección económica. |
| Firma inválida, body alterado o entorno/cuenta equivocados | Rechazo antes de modificar hechos/acceso. |
| Proceso cae tras persistir inbox o después de crear Checkout | Recuperación sin perder evento ni repetir cargo. |
| Lease vencido/respuesta antigua con worker nuevo | El worker anterior no confirma una proyección obsoleta. |
| `active` con pago pendiente/diferido o factura antigua sin pagar | No inventa cobertura; aplica solo política aprobada y evidencia adecuada. |
| Pago tardío, devolución parcial/total o disputa | Conserva el ledger y periodos; produce revisión/decisión trazable. |
| Factura cero, crédito o anotación de pago externo | Fuente diferenciada; sin ingreso bancario ficticio ni derechos no aprobados. |
| Alumno paga a preparador A; webhook llega con contexto B | Ningún movimiento de cupos ni acceso cruzado. |
| Concesión manual y nueva fuente comercial concurrentes | No sobrescribe regalo/acceso; resuelve con política o informa conflicto. |
| Reducción de cupo por debajo de activos | No elimina clientes ni pautas; conserva propuesta/conflicto. |
| Cancelación, baja deportiva o Connect desconectado | Tres hechos distintos; no continuar/cancelar cobros por una regla inventada. |
| Páginas incompletas, proveedor caído, estado desconocido | No interpreta ausencia como cancelación; conserva estado e informa incertidumbre. |
| Cuenta cambiada o sesión sin MFA | No abre Checkout ajeno, documentos o enlaces temporales. |
| Snapshot/cambio comercial concurrente con aceptación de última plaza | El resolutor usa revisión y bloqueo del contrato vigente; no supera cupo ni pierde vínculo. |

Las pruebas de dominio/fake pueden hacerse ya. La integración de persistencia,
permisos, fuentes comerciales y RPC requiere migraciones nuevas, matriz Dev de
`AGENTS.md`, SQL transaccional con `ROLLBACK` y concurrencia donde corresponda.
El núcleo simulado cubre los escenarios de la matriz con los límites de evidencia
de la sección 11; las pruebas de persistencia/servidor anteriores siguen pendientes.

## 9. Decisiones humanas mínimas antes de activar

| Decisión pendiente | Propuesta o preparación disponible | Hasta resolver |
| --- | --- | --- |
| Proveedor, entidad vendedora y configuración Connect | Stripe Billing + Connect, cobro directo/Dashboard completo; revisar condiciones y responsabilidades de la configuración | Sin alta ni aceptación de términos. |
| Planes de herramientas | Capacidad fija, precios/moneda/periodicidad/impuestos y condiciones versionadas | Catálogo solo sintético; no publicar tarifas inventadas. |
| Oferta del preparador y aceptación del alumno | Preparador propone precio y periodo de su servicio; quién puede cobrar y a quién debe quedar definido | Sin cargo ni suscripción real. |
| Comisión propia y costes del proveedor | Parámetro explícito y versionado; no interpretar «pendiente» como comisión 0 | No enviar application fees reales ni presentar márgenes. |
| Impago, prueba, gracia, cancelación y reembolsos | Separar dinero, cobertura y acceso; fijar inicio/fin y atención de incidencias | Registrar hechos de ensayo; no suspender ni renovar acceso real. |
| Ampliación/reducción de cupo y fuentes manuales | Fijar fecha efectiva, prorrateo, exceso y precedencia entre concesiones | Sin aplicación automática a `trainer_access`. |
| Fin de vínculo y desconexión del proveedor | Decidir quién cancela qué, saldo/reintegros y avisos al alumno | No habilitar ciclo real con cobros huérfanos. |
| Facturación y canal de contratación | Identificar emisor/responsable de cada factura y las condiciones del servicio; alcance inicial web | No declarar resueltas obligaciones fiscales ni habilitar compra móvil por inferencia. |

La propuesta comercial profesional es web. El Pro personal mantiene su integración
RevenueCat/tiendas, descrita en [PRO_LAUNCH.md](PRO_LAUNCH.md). No se añade por este
contrato un botón Stripe a la app móvil. Apple distingue servicios individuales
en tiempo real de otros contenidos/servicios: esa excepción no acredita por sí
sola nuestros programas asíncronos. Antes de incorporar contratación móvil debe
contrastarse el producto y canal con las reglas de cada tienda; este documento
no resuelve su clasificación.
[Apple, 3.1.3](https://developer.apple.com/app-store/review/guidelines/#other-purchase-methods).

## 10. Criterio real de entrega

El punto 14 puede avanzar ahora con dominio, fake, ledger de ensayo y pruebas.
No se marca como «cobros funcionando» por mostrar importes o completar una
redirección. Para cerrar integración hacen falta adaptador del proveedor probado,
asociaciones/conciliación/aislamiento de ambos circuitos, decisiones anteriores,
pruebas sandbox y aceptación del recorrido de cada pagador. Cobros reales,
contratación externa y producción conservan su autorización específica.

Este archivo se entrega al coordinador Trainer para su revisión e integración
documental; no modifica índices globales ni usa el índice Git compartido. Las
fuentes oficiales se consultaron el 21/10/2026 y soportan las capacidades citadas;
las tablas de estados internos, puertos, reglas y pruebas son propuestas propias
de EntrenaOP. El adaptador debe fijar una versión API compatible probada: no
copiar cabeceras preview o JSON de ejemplos como contrato estable del dominio.

## 11. Núcleo de simulación implementado y verificado

API pública en
[`trainer_commerce/mod.ts`](../supabase/functions/_shared/trainer_commerce/mod.ts):

- `model.ts`: contexto con circuito, entorno/namespace, proveedor/cuenta,
  vendedor/comprador/contrato; ofertas y órdenes; hechos de factura, pago y ajuste;
  fuentes manuales, revisiones y lease. Importes normalizados por línea, sin
  repetir el total de una factura por cada línea.
- `ports.ts`: proveedor canónico, verificador de eventos y almacén. Son contratos
  tipados; el futuro adaptador debe validar/normalizar el JSON externo.
- `policy.ts`: `evaluateCommerce` solo devuelve propuesta, conflicto, ausencia
  de cambio o `policy_required`. Exige `provider=fake` y `mode=simulation`; una
  política de fixture explícita puede proponer capacidad, nunca concederla.
  Sin política no deriva acceso, aunque registre evidencia de un pago simulado.
- `simulation.ts`: `FakeCommercialProvider`, `MemoryCommercialStore`,
  `FixtureEventVerifier` y `CommerceSimulation`. El proveedor devuelve referencias
  locales, sin URL pagable; el almacén separa órdenes, inbox, historial y evidencia
  económica, y conserva las fuentes manuales. Solo una orden de creación por
  contrato en este ensayo; cambios de plan, cancelación y onboarding siguen sin
  adaptador implementado.

La simulación comparte el mismo almacén al recrear el coordinador. Sus operaciones
de memoria no demuestran supervivencia a reiniciar el proceso, atomicidad SQL,
durabilidad de inbox/outbox ni coordinación entre máquinas. Las reclamaciones
de envío y conciliación reproducen las reglas de revisión y generación únicamente
en memoria. El worker con lease vencido o revisión antigua no puede confirmar;
una señal nueva durante la lectura exige reconciliar otra vez.

`FixtureEventVerifier` acepta exclusivamente pares cuerpo/prueba registrados en
el test: **no es un verificador criptográfico**. `Actor` representa evidencia de
identidad/MFA ya obtenida fuera del dominio; comprobar esos campos en el ensayo
no acredita Auth real ni impide que un llamador local invente la estructura.
No existe handler HTTP, endpoint desplegable, acceso a variables de entorno,
SDK/cliente Stripe, escritura SQL ni puerto de concesión de derechos reales.

El ledger conserva pagos históricos y trata devoluciones/disputas como hechos
separados. Una respuesta que intenta modificar un pago ya registrado se rechaza
para revisión. Esto no es una contabilidad financiera completa: reparto de pagos
entre líneas, créditos, prorrateos y ajustes requieren política y adaptador reales.
Suscripciones desconocidas, facturas incompletas, deuda anterior y evidencias
parciales nunca se interpretan como cobertura automáticamente aprobada.

Verificación realizada desde la raíz:

```text
node --experimental-strip-types --test supabase/functions/tests/trainer_commerce_test.ts
deno check --no-config --no-remote --no-npm supabase/functions/_shared/trainer_commerce/mod.ts supabase/functions/tests/trainer_commerce_test.ts
deno fmt --check --no-config supabase/functions/_shared/trainer_commerce supabase/functions/tests/trainer_commerce_test.ts
deno lint --no-config supabase/functions/_shared/trainer_commerce supabase/functions/tests/trainer_commerce_test.ts
```

Las 21 pruebas pasan: los 18 escenarios numerados y tres casos adicionales de
validación monetaria/datos, señales en vuelo y conservación de evidencia/copia.
La comprobación de tipos, formato y lint pasa en Deno 2.9.6 y las pruebas usan Node 24.19.0 sin
dependencias nuevas. No se ejecuta Flutter ni SQL porque no hay cambios en apps,
paquetes Dart, esquema o permisos; la integración persistente deberá ejecutar su
matriz correspondiente. Este tramo se entrega al coordinador sin commit propio
para respetar la ventana del índice Git compartido.

## Pasarelas y descuento militar · propuesta revisada el 28/10/2026

El flujo principal recomendado conserva tres contratos: EntrenaOP factura al
preparador en web mediante Billing; el preparador cobra a sus alumnos mediante
Connect y su propia cuenta de cobro; Pro digital del deportista en móvil conserva
Apple/Google con RevenueCat. No son tres suscripciones obligatorias para el alumno:
recibir y ejecutar lo pautado sigue incluido en su servicio con el preparador.
No se contrata ni configura cobro real en esta tarea.

Apple Pay es un medio de pago; no sustituye las compras integradas de una
suscripción digital en iPhone. La excepción de servicios individuales en tiempo
real de las normas de Apple no permite asumir que programas asíncronos o acceso
a contenido digital queden exentos. Antes de añadir un enlace de pago en la app
hay que contrastar el servicio concreto, región y requisitos de la tienda.
[Normas de Apple, 3.1.1 y 3.1.3(d)](https://developer.apple.com/app-store/review/guidelines/#in-app-purchase).
El Apple Developer/APNs para notificaciones es otra configuración; se mantiene
aplazada conforme pide Javier, sin renovaciones ni pagos iniciados.

El anual general de Pro queda confirmado en **39,99 €**, mensual **3,99 €**.
**34,95 €/año para militares** es una propuesta por diseñar: definir beneficiarios
(en activo/reserva y otros casos), verificación mínima, periodo acreditado,
renovación y convivencia con la suscripción ya comprada. Recomiendo empezar con
validación manual, conservar solo estado/fecha de revisión y evitar almacenar
copias de TMI/DNI por defecto. Es una recomendación, no una autorización de recogida.
El reconocimiento debe hacerse en servidor; una casilla o metadato editable no
concede el derecho. Antes de venderlo se debe decidir cómo aplica cada tienda
la tarifa y qué ocurre cuando caduca la acreditación, avisando al usuario y sin
cambiar silenciosamente una renovación contratada. No se crean productos,
cupones ni descuentos militares automáticos en esta tarea.

**Actualización del 19/12/2026:** Javier confirma el importe de 34,95 € cada
año mientras se mantenga la condición militar y prefiere evitar solicitar
fotografías de TMI de forma generalizada. Sigue pendiente acordar y validar el
procedimiento de acreditación y la continuidad del precio en cada tienda.

## Preparación Stripe · COM-022 · 28/10/2026

La web pública debe separar «Soy entrenador» (planes, registro e ingreso en
Trainer) de «Quiero entrenar» (app y Pro en las tiendas). Se reutiliza el registro
web de Trainer; no se crea otra identidad ni se concede acceso profesional por
registrarse. Este chat lleva contratos, integración y acceso; la web pública
presentará esas entradas cuando exista el recorrido de contratación verificado.
No se modifica ni publica `website/` en esta preparación.

### Código preparado y límite real

`_shared/trainer_commerce/stripe_sandbox.ts` reutiliza Context/Command/Offer y las
validaciones puras existentes. Es un adaptador HTTP de infraestructura, separado
del motor simulado. Solo acepta clave test, namespace `entrenaop-dev` y API fija
`2026-09-30.endive`, contrastada con la documentación vigente. No añade SDKs ni
paquetes. No está conectado a una función pública ni a Flutter: no es una
pasarela de producción ni un portal comercial completo.

- Valida cuenta canónica, precio activo, moneda, importe, periodicidad y comprador
  antes de crear una sesión de suscripción alojada en Stripe Checkout. Usa Price
  y Customer enlazados por infraestructura, nunca un importe enviado por Flutter.
- Acceso profesional cobra en la cuenta de EntrenaOP; servicio del preparador
  utiliza su cuenta Connect en cada petición. Debe estar lista para cobrar y
  recibir abonos. No reutiliza IDs entre cuentas ni permite mezclarlos.
- Una comisión debe ser explícita para el servicio del preparador; una decisión
  pendiente no se interpreta como cero. El cero de los fixtures es solo un ensayo.
- Idempotencia por namespace/cuenta/circuito/pedido; no hay reintentos ocultos ni
  cambio de clave tras timeout. Un pedido de más de 20 horas necesita conciliación
  antes de intentar crearlo de nuevo; no se confía indefinidamente en la retención
  del proveedor. Recuperar una sesión exige contrastar dueño, contrato y metadata.
- Respuestas acotadas, timeout, sin redirecciones HTTP y sin devolver errores
  privados. Solo se admite URL HTTPS del Checkout del proveedor.
- Verificación de webhook sobre cuerpo original con HMAC, ventana de cinco
  minutos, cuenta, entorno de pruebas y versión API. Devuelve una señal para
  conciliación, nunca concesión de acceso basada en el JSON del evento.

El adaptador requiere bindings persistidos/autorizados por servidor; no permite
exponer sus argumentos directamente al navegador. La firma no sustituye el
registro idempotente de eventos ni la conciliación canónica: ambos siguen por
integrar. No se ejecuta el motor simulado como política de acceso real.

Diez pruebas nuevas del adaptador, 21 del núcleo y 12 de transporte push pasan
localmente (43 en total). Deno comprueba tipos; el workflow `trainer-commerce.yml`
añade los contratos comerciales y TypeScript estricto a CI sin secretos ni
llamadas reales a Stripe. Se conservan los contratos de avisos agrupados y canales
por dispositivo, correctos contra Dev con ROLLBACK. No se aplica una migración ni
se modifica el worker en este tramo.

### Pendiente para un recorrido completo

1. Terminar/conectar la cuenta Stripe de pruebas y configurar credenciales de
   servidor/webhook fuera del repositorio. No se aceptan claves live en este módulo.
2. Catálogo versionado y precios profesionales aprobados; pedido, comprador,
   cuenta conectada y eventos duraderos con aislamiento. Cuenta y retorno Checkout
   jamás autorizan derechos por sí solos.
3. Acordar política de altas/bajas, pagos fallidos, cambios de cupo, comisiones y
   convivencia con regalos/accesos manuales antes de proyectar `trainer_access`.
4. Integrar pantallas web, Checkout/portal de gestión, conciliación, activación y
   ambos recorridos completos con Stripe sandbox. No se considera resuelto por
   devolver `payment_status=paid` desde una sesión.

El recorrido requiere suscripciones y plataforma en el asistente. Se recomienda
configuración por productos individuales: Managed Payments no soporta Connect;
no se confunde con automatización fiscal ni con facturación ya configurada.

Fuentes contrastadas el 28/10/2026:
[versión API](https://docs.stripe.com/api/versioning),
[Checkout](https://docs.stripe.com/api/checkout/sessions/create),
[cobros directos](https://docs.stripe.com/connect/direct-charges?platform=web&ui=stripe-hosted),
[firmas](https://docs.stripe.com/webhooks),
[pruebas sin fondos](https://docs.stripe.com/testing),
[incompatibilidad de Managed Payments con Connect](https://docs.stripe.com/payments/managed-payments#unsupported-integrations).

Punto de guardado: `76fc04a4`, remoto confirmado; CI comercial
[40724825943](https://github.com/jchjdev/entrenaop/actions/runs/40724825943)
correcta (32 contratos comerciales y TypeScript estricto). La sesión visual del
navegador/escritorio falla al iniciar con ruta de recursos inexistente; no se ha
controlado el panel de Stripe ni conectado una credencial. Javier completa el
asistente con instrucciones desde sus capturas. Continúa pendiente la integración
real sandbox; no se declara terminado el punto 14.

### Reglas iniciales aprobadas · 28/10/2026

Javier confirma explícitamente como base para la suscripción del entrenador:

- Acceso tras pago confirmado por servidor, sin concederlo por volver de Checkout.
- Cancelación al terminar el periodo ya pagado, conservando el historial.
- Regalos y accesos de ADMIN conservados como fuentes independientes del pago.
- Reducción de cupo sin expulsión automática de alumnos.

Se registra la aprobación, no una activación ya implementada. No determina por sí
sola precios/planes, comisiones, prorrateos, gracia por impago o gestión del exceso
de cupo; tampoco cómo se distingue una retirada de regalo de un bloqueo global
administrativo. La integración debe conservar estos límites hasta concretarlos.
El adaptador HTTP anterior no escribe `trainer_access` ni aplica estas políticas.

El control visual del PC vuelve a fallar al arrancar con «failed to write kernel
assets» y error de ruta del sistema. Se ha reiniciado el motor y contrastado el
fallo tanto en navegador como escritorio; no es una aprobación de usuario
pendiente. Javier decide actualizar la aplicación de ChatGPT/Codex. No se afirma
que esa actualización vaya a corregirlo hasta comprobarlo. No se cambian
permisos/configuración ni se manipula Stripe por una vía alternativa no verificada.

### Conexión del entorno de pruebas · 28/10/2026

Tras reiniciar la aplicación, el control del navegador vuelve a funcionar. Se
termina el asistente inicial con productos individuales, sin Managed Payments,
Invoicing independiente ni automatización fiscal adicional. Esto no acredita
configuración fiscal para venta real.

Javier confirma la autorización concreta solicitada después del bloqueo inicial
de la revisión automática. El complemento Stripe figura instalado tanto en su
ficha como en la consulta del gestor de complementos. La conexión se limita al
**Entorno de prueba de EntrenaOP**, cuenta `acct_1UV6mYPhGz4xntMQ`:

- Escritura: Checkout Sessions, Enable Connect in Sandboxes, Customers, Customer
  Portal, Prices, Products, Subscriptions y Webhook Endpoints/Event Destinations.
- Lectura: Accounts, Balance, Events, Invoices, Payment Intents y Payment Methods.
- Las demás categorías quedan sin acceso. No se autoriza la cuenta activa ni el
  modo de pruebas compartido de esa cuenta.

El primer retorno OAuth, iniciado antes del reinicio, no dejó el complemento
instalado. Se completó de nuevo el flujo desde su ficha y se comprobó la
instalación efectiva; no se considera suficiente pulsar Autorizar.
El conector ya ofrece herramientas y su listado de cuentas devuelve únicamente
`acct_1UV6mYPhGz4xntMQ`, con `livemode=false`; se comprueba así el alcance real de
la sesión, además de la ficha instalada. Su guía de integración se consulta con
un caso genérico de SaaS y cobro directo, sin enviar arquitectura, seguridad ni
reglas comerciales internas. Las recomendaciones no aprueban precios o políticas
que siguen pendientes.

Connect muestra completo el modelo **los comerciantes cobran directamente a sus
clientes**, coherente con el circuito alumno → preparador. El asistente crea
automáticamente la cuenta conectada de demostración `acct_1UVcymPhGzn3VDy9` y un
pago simulado de 100 EUR con comisión de ejemplo. No son una venta, tarifa ni
comisión aprobadas de EntrenaOP; no son prueba del adaptador propio. Esa cuenta
figura restringida, con requisitos pendientes y cobros/abonos suspendidos. No se
rellenan identidades, bancos ni datos privados para simular un alta real.

El panel verificado es
`https://dashboard.stripe.com/acct_1UV6mYPhGz4xntMQ/test/dashboard`.
Evidencia visual local ignorada: `build/stripe-sandbox-connected.jpg`.
No se leen/copían claves secretas ni se guardan credenciales en el repositorio.
Conectar el complemento no conecta el servidor: permanecen pendientes secretos
Dev, catálogo y precios aprobados, persistencia/conciliación, pantallas y pruebas
completas. No se despliega ni activa una pasarela por este avance de configuración.

### Contratación propia en Dev · 28/10/2026

Avance posterior a la conexión anterior: se aplica
`20261028201107_trainer_commercial_checkout.sql` exclusivamente en el proyecto
`sxbxfjqgoddzhtcyhalw`. Añade catálogo privado versionado, comprador por cuenta,
pedidos, recibos únicos y eventos. La guarda de lease nula se completa en
`20261028205025_trainer_checkout_lease_guard.sql`.
Preparar un pedido no concede derechos. Las
tablas quedan fuera del acceso de clientes; las RPC propias verifican cuenta y
correo confirmado, y preparar/ejecutar compra exige MFA. El endpoint de servidor
solo admite `service_role`, no las claves de un usuario de la app.

La pantalla `/subscription` permite contratar antes de tener habilitado el panel;
la guardia mantiene cerradas las herramientas profesionales hasta el acceso
efectivo y MFA. El retorno de Checkout pide conciliación del pedido propio; no
usa su query string para conceder acceso ni acepta precios/cupos del cliente.
La función `trainer-commerce` verifica Auth/MFA en acciones propias y firma HMAC
en webhooks. Se releen Checkout, suscripción, factura e InvoicePayment/PaymentIntent
canónicos en la versión `2026-09-30.endive`; se exigen comprador, precio,
importe, moneda, cantidad y periodo enlazados. No basta con una suscripción
`active` ni con marcar una factura pagada fuera de Stripe. Se rechazan saldos,
descuentos y prorrateos en este primer contrato de ensayo.
[Cambio de esquema de Invoice](https://docs.stripe.com/changelog/basil/2025-03-31/add-support-for-multiple-partial-payments-on-invoices).

Los recibos no se duplican. La exclusión temporal por pedido evita procesados
simultáneos; los avisos duplicados releen el estado canónico y solo se marcan
completados tras conciliar. Una creación incierta antigua se busca en Stripe;
si no puede acreditarse una búsqueda completa no se repite a ciegas un POST con
una clave de idempotencia que podría haber caducado.

Fuentes comerciales y manuales se conservan separadas, proyectadas sobre el
`trainer_access` existente. El cupo efectivo es el mayor vigente, no una suma;
cancelar conserva el periodo pagado y los regalos independientes. Cron revisa
vencimientos cada minuto sin terminar relaciones ni borrar alumnos/historial.
El vencimiento por servidor no depende de que Cron se ejecute puntualmente.
El setter ADMIN existente modifica la fuente manual: retirar un regalo no
revoca un periodo comprado. Suspensión global por ADMIN y representación visual
de cada fuente quedan pendientes de concretar antes de vender.

Objetos creados solo en sandbox `acct_1UV6mYPhGz4xntMQ`:

- Producto `prod_entrenaop_trainer_sandbox_v1` y precio
  `price_1UVdDqPhGz4xntMQW9YlmGFC`: **1 EUR mensual simulado y cinco plazas**.
  No constituye propuesta de tarifa comercial.
- Portal `bpc_1UVdMyPhGz4xntMQ0qLdmor8`: método de pago, facturas y cancelación
  al final del periodo, sin cambios de plan ni prorrateos.
- Webhook `we_1UVdU9PhGz4xntMQMLBB6QbD` a la Edge Function Dev, con ocho eventos
  Checkout/factura/suscripción, firma y versión API fijadas.

Se conectan la clave existente del sandbox y su firma de webhook como secretos
de Supabase Dev, junto con ID de portal y bandera de entorno. En este paso sí
se usan las credenciales existentes mediante el panel autorizado; no se crean
ni rotan claves, no se usan claves activas y no se guardan en Git o en la app.
El archivo temporal ignorado se elimina tras cargar secretos. Antes de producción
se debe sustituir el permiso amplio de prueba por una clave restringida al
contrato realmente necesario.

`commerce_private` se incluye en `BACKUP_SCHEMAS`, compartido por exportación y
ensayo de restauración. La comprobación del publicador detectó inicialmente la
omisión y detuvo la subida; se corrige la lista sin debilitar esa prueba.

Validación local y de esquema aplicado: análisis Trainer sin incidencias,
296 pruebas Flutter, 40 pruebas Node, tipos TypeScript estrictos y Deno correctos.
El contrato SQL nuevo y seis regresiones de acceso, MFA, autoentrenamiento,
cartera, operativa y ciclo de asignaciones pasan cada uno con ROLLBACK. Historial
local y Dev contrastados tras aplicar la migración. La función está desplegada
en Dev; la publicación y aceptación del pago simulado se acreditan en el apartado
siguiente y no se deducen de esas pruebas.

El bloque comercial completo sigue abierto: precios finales, términos/fiscalidad,
política de reembolsos/disputas, conciliación programada y
monitorización operativa deben cerrarse antes de modo activo. No están incluidos
cobros alumno → preparador, cambios de plan ni compras Pro de las tiendas. No se
modifica la web pública ni se despliega producción.

La suspensión profesional por ADMIN se incorpora el 01/11/2026 como un estado
independiente de ambas fuentes comerciales. Bloquea el acceso profesional aun
con un periodo pagado, sin cancelar el contrato ni modificar sus recibos. La
gestión de esa suscripción permanece disponible y el efecto económico requiere
una gestión separada. Ni comprar ni regalar un nuevo acceso puede levantar la
suspensión. [Contrato de permisos](TRAINER_ACCESS_2026_10_20.md#suspensión-profesional-y-concesiones-manuales--01112026).

#### Publicación y aceptación del sandbox · 28/10/2026

Trainer Dev publica la revisión `43b5ff8eb4e6063b917124f8ffcf1d7c860807fb`
mediante la ejecución `40767911505`, con validación y despliegue correctos.
Se verifica por HTTPS el manifiesto, entorno, proyecto, arranque y hash del
JavaScript. ADMIN también publica correctamente `40767911538`; la copia de Dev
`40767911451` finaliza sin error. No se usa el administrador de archivos Hostinger.

Se prueba desde la sesión web propia ya verificada con MFA: contratar → Checkout
del sandbox → tarjeta oficial ficticia → retorno → conciliación automática.
La pantalla confirma el pago y el servidor registra una factura única, estado
activo y periodo hasta el 28/11/2026. Las cinco plazas y la fuente manual previa
se conservan; no se concede Pro. Este recorrido prueba compra y conservación
del regalo; el alta desde cero está cubierta por el contrato SQL transaccional.
El portal abre la factura pagada y permite gestionar el método de pago.
Se cancela la renovación desde ese portal. Stripe conserva el periodo hasta el
28/11 y el servidor refleja la cancelación programada sin duplicar el recibo ni
cerrar el acceso. El modo flexible usa `cancel_at` en vez del indicador clásico;
se normaliza únicamente cuando coincide con el final del periodo acreditado,
con prueba de regresión y ajuste desplegado en la función Dev.
[Diferencia documentada del modo flexible](https://docs.stripe.com/billing/subscriptions/billing-mode/compare#scheduled-subscription-cancellation).
Los eventos Checkout, factura, alta y actualización de la suscripción están
recibidos y completados en el ledger privado.

Los endpoints Dev se comprueban también por HTTP: sesión ausente y origen ajeno
devuelven 403; firma de webhook inválida devuelve 503 sin aceptar ni registrar
evidencia. El contrato SQL y el historial quedan contrastados con **247
migraciones coincidentes**, incluida la guarda de lease. El asesor informa seis
tablas privadas con RLS sin políticas, deliberadamente sin permisos de lectura
directa; no se presentan las advertencias preexistentes como corregidas aquí.
Los 46 tests de herramientas ADMIN y 17 de Trainer pasan tras incorporar el
esquema a las copias. Las cuatro regresiones HTTP adicionales verifican sesión,
MFA, origen/entorno, firma y retorno idempotente de un webhook ya completado.

Evidencia local ignorada: `build/trainer-commerce-paid.png` y
`build/trainer-commerce-confirmed.png`. El único siguiente
recorrido comercial recomendado es acordar tarifas y políticas de contratación
para ampliar el ensayo. Citas con hora permanecen como propuesta TRN-041. No se
declara cerrada la comercialización real ni el circuito alumno → preparador.

### Catálogo ampliado de sandbox · 31/10/2026

El catálogo de prueba añade veinte ofertas mensuales: Básico, Profesional,
Completo y Básico con directorio, con 5/10/20/50/100 plazas. Importes en
[el borrador autorizado para ensayo](TRAINER_PRICING_DRAFT.md). Son ofertas de
**acceso profesional y capacidad**: no se atribuyen todavía derechos Pro o de
directorio comercial a sus etiquetas. La interfaz declara ese límite.
La oferta previa de 1 EUR se conserva para continuidad, pero se oculta del
selector moderno. El estado público de la contratación incluye su oferta y
precio. Un reintento sobre el mismo pedido conserva la oferta; elegir otra con
un pedido preparado/abierto no reutiliza silenciosamente el pago anterior.
La confirmación sigue dependiendo de evidencia canónica del proveedor, no del
retorno del navegador. Se conservan regalos, separación de Pro y cancelación
al final del periodo acreditado. No se implementan aún cambios de plan, prorrateo,
cobros alumno → preparador ni precios reales. Fiscalidad/Stripe Tax pendientes.

Las veinte combinaciones pasan el contrato SQL con ROLLBACK: preparar no concede
acceso; la evidencia simulada de pago proyecta exactamente su cupo; se rechazan
identidad ajena y aal1. Esto no acredita veinte pagos con tarjeta en Checkout.
La aceptación con tarjeta ficticia de la oferta antigua del 28/10 conserva su
alcance histórico; la primera aceptación del catálogo nuevo se acredita más abajo.

### Publicación comprobada del catálogo y creador · 31/10/2026

El código de `eaf091ec` está incluido en la revisión publicada `9ee9acfa`.
Trainer termina correctamente en [41227859256](https://github.com/jchjdev/entrenaop/actions/runs/41227859256)
y ADMIN en [41228571275](https://github.com/jchjdev/entrenaop/actions/runs/41228571275).
Se verifican por HTTPS identidad, revisión, arranque y hash de JavaScript de
ambos portales: `development`, proyecto `sxbxfjqgoddzhtcyhalw`. Publicación
automática, sin administrador de archivos Hostinger. Las 421 pruebas de Trainer
incluyen conservar la oferta pendiente y recuperar la contratación preparada
por otra pestaña. En esta publicación inicial aún faltaba la prueba manual, acreditada después.
El ensayo activa acceso/cupo, no concede aún Pro ni la
elegibilidad comercial del directorio. No se activan cobros reales.

### Prueba manual del catálogo nuevo · guía reutilizable

1. Crear una cuenta desde Trainer, confirmar el correo y entrar. Usar una
   cuenta sin regalos previos de ADMIN para comprobar la activación desde cero.
2. Abrir «Suscripción profesional · pruebas» y completar su doble factor.
3. Elegir cupo y nivel. Comprobar el importe antes de abrir Checkout.
4. Usar la tarjeta ficticia 4242 4242 4242 4242, fecha futura y CVC de prueba.
5. Volver al portal: el pago pendiente no debe habilitar el panel. Tras acreditar
   el pago, comprobar suscripción activa y capacidad del plan contratado.
6. Cancelar desde «Gestionar suscripción»: conservar periodo pagado e historial.

El ensayo no concede todavía Pro ni elegibilidad comercial del directorio.
Para ensayar compras sucesivas de otros niveles usar otra cuenta mientras no
esté implementado el cambio de plan; no confundir cancelar renovación con
terminar inmediatamente el periodo ya acreditado. No se valida aquí venta real.

### Aceptación del primer pago del catálogo nuevo · 31/10/2026

Javier completa Checkout y entra al panel. Se contrastan el pedido con su sesión
Stripe de sandbox: estado complete, payment_status paid, livemode false,
2.490 céntimos EUR y la misma suscripción. En Dev queda una factura registrada,
contrato activo, cupo efectivo de cinco y manual_enabled=false: las plazas
proceden del pago, sin regalo de ADMIN. Corresponde a Completo · 5 alumnos,
24,90 EUR ficticios/mes y cobertura hasta el 30/11/2026. No concede todavía
Pro o elegibilidad comercial del directorio. Se acredita este caso, no veinte
compras por Checkout ni cobros reales.

Javier indica que creía haber elegido más de cinco plazas. El contrato y Stripe
registran cinco; no hay evidencia de qué selección mostró antes el navegador.
La revisión detecta una vía que reiniciaba el cupo: al abrir el autenticador se
sustituía la contratación. Se conserva ahora su pantalla apilando la verificación
y regresando a ella; las entradas directas al autenticador mantienen la vuelta
normal a Suscripción. Volver no inicia pagos automáticamente. La regresión
elige diez plazas y complemento, verifica MFA, conserva la selección y envía
solo esa oferta al confirmar de nuevo. No se modifica la suscripción probada
ni se concede cupo manual para ocultar la diferencia. Los cambios de plan de
una suscripción activa siguen fuera del ensayo implementado.

### Cambios de plan y plazas · 02/11/2026

Trainer permite revisar otra oferta y confirmar un cambio de la suscripción
existente, sin abrir una segunda compra. Se muestran cuota futura, importe ahora
y fecha efectiva antes de confirmar. El servidor calcula la transición y Stripe
calcula la diferencia; Flutter no envía importes ni concede derechos.

- Ampliaciones y subidas sin pérdida de prestaciones: diferencia proporcional
  del periodo restante, con la misma fecha de renovación. Solo se aplican tras
  acreditar el pago. Una factura pendiente conserva la cobertura anterior y puede
  resolverse en la página alojada de Stripe.
- Reducciones de plazas, nivel o complementos: al renovar, sin cargo inmediato.
  También se difieren los cambios mixtos que reducen alguna cobertura o no
  aumentan el importe. Profesional/Completo conservan el directorio incluido al
  sustituir el extra de Básico; su elegibilidad comercial sigue sin activarse.
- Nunca se termina un vínculo por reducir el cupo. Si queda excedido, los alumnos
  actuales conservan su servicio; la aceptación de nuevas incorporaciones se
  bloquea. Las invitaciones pendientes no reservan plazas.
- Se puede anular un cambio pendiente. Una renovación ya pagada se concilia,
  incluso si coincide con la anulación. La cancelación ordinaria de renovación
  sigue en «Gestionar suscripción»; conviene anular antes un cambio programado.
  La suspensión profesional permite anular cambios, pero bloquea confirmar
  nuevos cargos; no retira el acceso a la gestión de la suscripción.

`orders.offer_id` conserva la compra original; `current_offer_id` identifica
solo la cobertura acreditada. Cada transición guarda origen, destino, revisión,
fecha de cálculo, factura o fases de renovación y su estado. La misma lease,
restricción de cambio abierto e idempotencia del proveedor protegen reintentos.
Los webhooks de facturas, suscripciones y fases consultan recursos canónicos y
concilian el pedido; los datos del navegador o metadata no son prueba de pago.
Regalos manuales y suspensión administrativa conservan prioridad y auditoría.

Migraciones Dev `20261102074159` y `20261102081757`; servidor
`trainer-commerce` publicado con los nuevos eventos de sandbox. Los contratos
SQL transaccionales verifican reducción con ocho alumnos y cinco plazas,
incorporación bloqueada, pago pendiente, recibo/revisión únicos, aislamiento,
MFA, regalos y suspensión. El ensayo de registro web se ajusta al campo
`suspended` del contrato existente, sin eliminar sus comprobaciones de permisos.
El adaptador y HTTP suman 53 pruebas; la UI verifica revisión sin cobro,
confirmación explícita, anulación de reducción y destino de factura permitido.

Se contrastó una vista previa real de Stripe sandbox: crédito y débito del
periodo restante y total proporcional. Esto no acredita todavía un recorrido
manual completo de ampliación, renovación y pago fallido en el portal publicado.
Los casos automáticos de fases/pago utilizan respuestas simuladas; antes de
comercializar deben validarse también reloj de prueba, permisos de la clave,
autenticación bancaria, cancelación y ausencia de doble cobro con Stripe real
en sandbox. No se modifica la suscripción de prueba de Javier para fingir esa
aceptación.

Límites del piloto: una suscripción y un ítem, cantidad uno, mensual, cobro
automático y periodo previo pagado. No admite impuestos, descuentos, saldos
externos ni prorrateos con arrastre por importe inferior al mínimo de cobro. La
revisión vale diez minutos; una operación incierta antigua exige conciliación,
no otra compra. Pro, directorio comercial, dinero real y cobros alumno →
preparador siguen pendientes. La fiscalidad debe concretarse antes del modo activo.

Siguiente recorrido comercial único: aceptar en sandbox un cambio de plazas,
su reducción/anulación y un pago pendiente; después concretar tarifas finales
y fiscalidad antes de comercializar.

### Publicación verificada del cambio de plan · 02/11/2026

ADMIN sirve `c647fa60378aa8239469b5795ff20c19c8ef1a1b`
([publicación correcta](https://github.com/jchjdev/entrenaop/actions/runs/41412767852));
Trainer sirve `689117c06f5acb99983f61f2a78efc5480edbd31`
([publicación final correcta](https://github.com/jchjdev/entrenaop/actions/runs/41414675847)).
El segundo commit conserva la anulación durante suspensión sin permitir nuevos
cargos. Verificados por HTTPS entorno `development`, proyecto
`sxbxfjqgoddzhtcyhalw`, identidad, hash, entrada activa y cabeceras de ambos
portales. `trainer-commerce` v7 está activo en el mismo Dev; las tres acciones
nuevas rechazan sesión ausente por HTTP. Los eventos de fases están habilitados
solo en el sandbox de Stripe.

277 migraciones coincidentes y seis contratos SQL transaccionales correctos.
Análisis de las tres aplicaciones limpio; 1.625 pruebas raíz (una omisión previa),
368 ADMIN (dos previas), 436 Trainer y 64 de UI común. Tipos estrictos y
[53 pruebas de servidor correctas en GitHub](https://github.com/jchjdev/entrenaop/actions/runs/41412767831).
Se comprueba en navegador el lateral gris de Trainer en claro/oscuro y ADMIN
en claro, preservando el área de trabajo. Capturas locales ignoradas en
`build/trainer-changes/`. El recorrido manual de cambios en Stripe sandbox
sigue pendiente: la publicación y las pruebas simuladas no lo sustituyen.

### Alta, pago y primera pauta en Dev · 14/12/2026

Los siete webhooks pendientes del 02/11 corresponden a un único pedido de
sandbox. Stripe confirma que caducó su ventana de reenvío. Se compararon los
recursos actuales con el registro del pedido: la factura estaba pagada y tenía
recibo, una fase quedó liberada y la otra se aplicó en la renovación. El periodo
pagado coincide en Stripe y EntrenaOP. Los asientos históricos conservan su
estado original.

Ensayo con dos cuentas ficticias. Alta del preparador en Trainer Dev,
confirmación por correo en el mismo navegador y MFA. Checkout de Stripe sandbox
para Básico con siete plazas y 14,90 EUR al mes simulados. El retorno confirmó
el pago, un recibo y siete plazas activas por suscripción. Los tres webhooks
nuevos (`checkout.session.completed`, `customer.subscription.created`,
`invoice.paid`) quedaron completados. La invitación ocupó una plaza solo al
aceptarse desde la sesión autenticada del alumno. Desde la ficha en Trainer se
creó y pautó «Rodaje QA · Trainer Dev», carrera de 600 m. La cuenta Free
recuperó la pauta, su aviso y la vista previa sin requisito Pro mediante las
consultas de la app del deportista. El ensayo del alumno fue de API, sin móvil
conectado. Se comprobó el destino del enlace de alta en `website/next`, sin
publicar la página comercial.

El ensayo detectó una espera indefinida si el router sustituía la ruta de MFA
al volver a la oferta. La corrección libera el estado de carga al abrir el
autenticador y conserva el cupo, el complemento y la confirmación explícita de
la compra. La prueba de regresión reproduce la sustitución de ruta.

### Cambios de plazas en Stripe sandbox · 14/12/2026

Desde Trainer Dev se amplió la cuenta ficticia de 7 a 10 plazas. La revisión
mantuvo el cupo original hasta que Stripe confirmó 2,99 EUR de prorrateo. La
fecha de renovación quedó igual. En la ampliación siguiente, a 12 plazas, la
tarjeta de prueba provocó un rechazo de 1,60 EUR. Trainer conservó las 10 plazas,
el acceso y la cobertura ya pagada. La anulación en Trainer dejó la factura
anulada en Stripe, con cero cobrado.

La bajada de 10 a 7 plazas se programó en Trainer Dev a 0 EUR inmediatos. Un
primer reloj adelantó la fecha de Stripe respecto a la de EntrenaOP y las guardas
de vigencia conservaron el cupo anterior. Para comprobar la transición completa,
se vinculó una cuenta ficticia nueva a un reloj de Stripe con un vencimiento que
coincidía con la hora real. Se compró y programó la bajada desde Trainer. A las
06:47, hora peninsular, quedaban 10 plazas. Tras el vencimiento de las 06:49,
Stripe cobró 14,90 EUR simulados. El webhook de factura pagada se completó y el
servidor aplicó las 7 plazas y el periodo hasta el 14/01/2027. Se comprobó el
resultado en el portal tras actualizar. El mensaje anterior de cambio programado
seguía visible en esa pestaña y desapareció al recargar.

Pasaron las 53 pruebas del servidor y el contrato SQL de cambios contra Dev con
ROLLBACK. Se reutilizaron el portal, el cobro y la conciliación existentes.
El siguiente paso comercial es cerrar tarifas y fiscalidad antes de pasar a
cobros reales.

### Revisión del catálogo y cobros de Trainer Dev · 21/12/2026

Contrastado el catálogo de Dev con Stripe sandbox: las 384 ofertas de los
cuatro tipos comerciales (96 cupos por tipo) y la oferta histórica de 1 EUR
coinciden por identificador, importe, moneda y periodicidad mensual. Stripe
conserva además los 16 precios históricos de la versión inicial, retirados del
catálogo de contratación actual de EntrenaOP. Se conservan para historial y
contratos anteriores.

De los 55 eventos registrados quedan 16 sin completar. Siete corresponden al
ensayo del 02/11 ya documentado. Los nueve restantes corresponden todos al
pedido del primer reloj del 14/12: se han cotejado las facturas, suscripción y
fase con Stripe. El reloj adelantó la renovación al 14/01/2027; Stripe muestra
el tramo futuro de siete plazas y EntrenaOP mantiene diez plazas con cobertura
hasta esa fecha. Los eventos conservan su estado original; queda por comprobar
la recuperación de entregas pendientes con una cronología realista antes de
aprobar el circuito para cobros reales. La segunda prueba de reducción, con el
vencimiento alineado, sí aplicó siete plazas y el periodo siguiente.

Las 53 pruebas del servidor de comercio pasan de nuevo. El piloto utiliza
exclusivamente Stripe de prueba. El catálogo definitivo y su fiscalidad siguen
pendientes, así como las prestaciones Pro por contratación profesional y el
asistente de planificación. El siguiente paso de producto es acordar qué niveles
se ofrecerán al inicio y completar sus prestaciones antes de activar la venta.

### Pro incluido y cupo de los tres planes · 21/12/2026

Javier confirma los tres niveles. La migración Dev `20261221104500` centraliza
las fuentes vigentes en servidor. La oferta actual pagada habilita Pro personal
del preparador en Profesional y Completo; Completo da también acceso autónomo a
los alumnos externos con vínculo aceptado vigente. No se crean regalos ni
suscripciones de tienda al adquirir o finalizar el servicio. Las compras
personales, los regalos y las cuotas de medios mantienen sus reglas.

Javier confirma extender la protección de cupo a los tres planes. La migración
Dev `20261221105900` bloquea contratación y cambio si el destino es insuficiente,
con revalidación al confirmar y reserva del cupo desde la confirmación. Anular
recupera la capacidad de incorporación. El preparador finaliza primero el servicio
de los alumnos que ya no entrena, preservando el historial. Esto sustituye la
regla del 02/11 que permitía una reducción inferior al número de alumnos activos.
Cambiar de nivel retira solo la prestación incluida que corresponda. Cancelar
mantiene la cobertura pagada; caducidad, suspensión o fin del vínculo eliminan
su fuente específica. Para mí no ocupa plaza ni concede otro origen. Los permisos
no dependen de Flutter.

Las tres aplicaciones distinguen las fuentes comerciales y mantienen la ficha y
gestión de compras de tienda. Pasan el contrato SQL nuevo y las regresiones de
regalos, cuotas, compras, catálogo, suspensión y cambios, con ROLLBACK. Las 349
migraciones coinciden con Dev. Análisis limpio en las tres aplicaciones; baterías
completas de 2.030 pruebas raíz (una omisión previa), 422 ADMIN (dos previas) y
473 Trainer correctas. También se comprueba la confirmación de una compra
personal mientras existe Pro incluido y la aceptación de invitaciones antes y
después de cancelar o aplicar una reducción programada.
ADMIN Dev publica `cf367d6a` y Trainer Dev `d32a436e`. Ambos manifiestos HTTPS
confirman el proyecto `sxbxfjqgoddzhtcyhalw`, entorno `development` y fuentes
limpias. Publicaciones verificadas en GitHub: ADMIN `50775253130` y Trainer
`50776622425` (reintento de la transferencia FTPS del paquete validado).
La aceptación con pedidos reales de sandbox y dispositivos actualizados sigue
pendiente. El catálogo permanece de prueba; se incluye una propuesta de ajuste
del suplemento de Completo en [precios](TRAINER_PRICING_DRAFT.md).

El siguiente bloque de prestaciones es el asistente profesional. El motor actual
trabaja con preparación y estado propios del deportista; la meta profesional es
un contrato versionado por pareja entrenador/alumno. Para reutilizar el motor,
debe recibir un contexto profesional explícito, con acceso autorizado a la
evidencia pertinente, disponibilidad y material acordados. La propuesta se revisa
en Trainer y se publica mediante el flujo existente de asignaciones. No se debe
ejecutar como el alumno, alterar su programa autónomo ni duplicar el algoritmo.

### Aceptación de Profesional y Completo en Stripe sandbox · 21/12/2026

Con cuatro cuentas ficticias nuevas y sesiones autenticadas (MFA en las dos
cuentas de preparador), se abrió el Checkout de Dev desde `trainer-commerce`.
Stripe confirmó ambos pedidos pagados: Profesional de cinco plazas, 19,90 EUR
mensuales, y Completo de cinco plazas, 24,90 EUR mensuales. Dev registró un
recibo por pedido, cobertura pagada y el cupo de cinco; antes del pago los
pedidos estaban abiertos sin cobertura.

Se enviaron y aceptaron invitaciones reales desde las sesiones de esos usuarios.
Profesional habilitó Pro del preparador y mantuvo al alumno en Free (8 ejercicios
y 4 sesiones propias). Completo habilitó Pro del preparador y del alumno vinculado
con sus fuentes comerciales respectivas. Se finalizó el vínculo de Completo y se
verificó el retorno del alumno a Free; una nueva invitación aceptada restauró Pro.
Desde el portal de Stripe se canceló la renovación de Completo: el servidor
conserva ambos accesos hasta el 21/01/2027 y el vínculo activo. Queda la aceptación
visual en el móvil y la comprobación de la expiración real de ese pedido.

En la entrega inicial de eventos, Stripe registró HTTP 503 para cinco intentos
concurrentes. Dos se recuperaron mediante reintento automático y los tres
restantes mediante reenvío individual desde el destino de webhooks de Dev.
Los nueve identificadores de evento del ensayo inicial quedaron completados,
con un solo asiento de recibo por pedido. Los reenvíos no duplicaron cobertura
ni plazas. Los eventos históricos del 14/12 y 02/11 se tratan por separado.

Profesional pasó a Básico en la renovación. Se alineó el fin del periodo del
reloj de Stripe con el reloj de Dev (13:15:41 UTC del 21/12), se confirmó el
cambio a cero EUR inmediatos y se conservó el Pro del propietario hasta dicho
vencimiento. Stripe emitió y pagó la factura de renovación por 12,90 EUR;
Dev aplicó Básico, amplió la cobertura a 21/01/2027 y retiró el Pro incluido del
preparador, preservando el vínculo, las cinco plazas y el alumno Free. Los dos
eventos de renovación se completaron. Se anuló una nueva revisión de precio
que devolvió un error al calcularse con el reloj adelantado.

En una tercera cuenta de preparación, sin reloj acelerado, se contrató Básico
de cinco plazas por 12,90 EUR. El paso a Profesional cobró 7 EUR de prorrateo y
concedió Pro al preparador. Se vinculó un alumno Free y se ascendió a Completo
por 5 EUR de prorrateo, concediendo Pro al alumno ya vinculado. El importe y
la fecha de renovación quedaron en 24,90 EUR y 21/01/2027, respectivamente.

Los refrescos posteriores a los prorrateos devolvían HTTP 503. Una prueba SQL
transaccional reprodujo `42702`: el alias `c` de `change_evidence` colisionaba con
la variable de plan de la función. La migración Dev `20261221132500` renombra
únicamente ese alias, preservando la validación de factura y los permisos.
El contrato de cambios comprueba evidencia pendiente, aplicada y desconocida,
con una nueva conciliación tras aplicar. Falla antes de la migración y pasa
después con ROLLBACK. El refresco autenticado del pedido real de prueba volvió
a responder correctamente y los seis eventos de alta/cambio pendientes se
reenviaron con éxito. Dev confirma los 18 eventos nuevos completados y los seis
recibos correspondientes a los tres pedidos, sin duplicados. El contrato de
Pro incluido también pasa con ROLLBACK. Las 350 migraciones locales coinciden
con Dev.

**Recomprobación de Completo · 21/12/2026:** Stripe confirma la cancelación
programada para el 21/01/2027 a las 13:07:13 UTC. La suscripción de prueba no
tiene reloj acelerado. Dev conserva Pro del preparador y de `pro128` durante
el periodo pagado y `free128` sigue en Free. Se ensaya el vencimiento del mismo
pedido dentro de una transacción con ROLLBACK: ambos pierden Pro incluido y
se conserva el vínculo. Después de revertir, `pro128` vuelve a tener su cobertura
original. También pasan los contratos de Pro por plan y cambios de suscripción.
La llegada externa del evento de caducidad de ese pedido sigue pendiente.
