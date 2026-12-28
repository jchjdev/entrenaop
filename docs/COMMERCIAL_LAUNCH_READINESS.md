# Preparación fiscal y condiciones comerciales de lanzamiento

**Borrador interno · 23/12/2026.** Propuesta para revisión de Javier y de su
asesoría antes de habilitar ventas. El catálogo y la conciliación de Stripe
han pasado las pruebas en Dev. La incidencia de Apple sobre el aislamiento de
la tarifa especial sigue abierta. [Evidencias de pagos](TRAINER_COMMERCIAL_CONTRACT.md#renovación-y-contracargos-en-stripe-sandbox--23122026).

## 1. Titular y alta de la actividad

Javier confirma que será el titular como persona física y que ya ha consultado
su situación profesional y obtenido autorización de compatibilidad. La confirmación
es de Javier. La Ley 53/1984, artículo 14, regula el reconocimiento previo de
compatibilidad para actividades privadas, con la regulación específica del personal
militar del RD 517/1986.
[Ley 53/1984](https://www.boe.es/buscar/act.php?id=BOE-A-1985-151) ·
[RD 517/1986](https://www.boe.es/buscar/act.php?id=BOE-A-1986-7014).

Javier prefiere aplazar las gestiones fiscales y de facturación por el momento.
El proyecto continúa en fase de pruebas, con los cobros reales deshabilitados.
Las obligaciones aplicables a la venta y su fecha de inicio siguen pendientes
de determinar. La asesoría deberá concretar:

- Identidad del titular que vende el servicio, domicilio fiscal y NIF.
- Alta censal (modelo 036), actividad o epígrafe correspondiente y fecha de
  inicio. Revisar también los gastos preparatorios, ya que el inicio fiscal
  puede preceder a la primera venta.
- Alta en RETA si procede, situación de pluriactividad y cotización aplicable.
  Ingresos reducidos no constituyen una exención automática de RETA; la
  habitualidad se valora atendiendo a las circunstancias de la actividad.
- Posible régimen de IVA, obligaciones de IRPF, registros de ingresos y gastos,
  tratamiento de comisiones de proveedores, facturas, operaciones
  intracomunitarias y declaraciones que correspondan. Valorar en 2027 el
  régimen especial de declaración anual de IVA para pequeños empresarios si
  resulta aplicable; tiene requisitos, exclusiones y pagos a cuenta.

Fuentes oficiales: [alta censal 036](https://sede.agenciatributaria.gob.es/Sede/censos-nif-domicilio-fiscal/tramites-censales-relacionados-empresarios-profesionales-retenedores/preguntas-frecuentes-modelos-036-037.html),
[RETA](https://www.seg-social.es/wps/portal/wss/internet/Trabajadores/Afiliacion/10548/32825),
[RDL 43/2026](https://www.boe.es/eli/es/rdl/2026/11/24/43).

Datos legales definitivos que se incorporarán en las superficies públicas:
nombre o razón social, domicilio, NIF, vías de contacto e información de
registro cuando corresponda. La web informativa incorpora los cuatro textos
de preparación, con identidad y domicilio pendientes de completar localmente
y revisión previa a la publicación. La app muestra información de privacidad
y uso de la versión de pruebas. [Preparación de la web](WEBSITE.md#preparación-legal-e-informativa--23122026).

## 2. Cobro e impuestos según el producto

| Producto | Circuito probado | Trabajo fiscal pendiente |
| --- | --- | --- |
| Pro individual, incluidas tarifas especiales y campañas | App Store / Google Play y RevenueCat | Verificar acuerdos, categoría fiscal y liquidaciones del proveedor; contabilizar ingresos, impuestos y comisiones según su función contractual y territorio. |
| Básico, Profesional y Completo de Trainer | Stripe Billing / Checkout web | Determinar IVA, precios, territorio, identificación fiscal del cliente, facturación y rectificaciones. |
| Servicios de entrenador al alumno | Proyecto futuro, no activado | Definir vendedor de la prestación, su factura, responsabilidad, comisiones y configuración fiscal de Connect en un bloque posterior. |

En Google Play, Google liquida el IVA de las ventas digitales a consumidores
de la UE realizadas por su sistema de facturación. En Apple, sus acuerdos y
los informes financieros determinan impuestos, comisión e ingresos por país.
Estas liquidaciones no sustituyen las declaraciones propias del titular.
[Google Play: IVA](https://support.google.com/googleplay/android-developer/answer/138000?hl=en-GB) ·
[Apple: pagos e ingresos](https://developer.apple.com/help/app-store-connect/getting-paid/view-payments-and-proceeds/) ·
[Apple: acuerdo vigente](https://developer.apple.com/support/terms/apple-developer-program-license-agreement/).

Para Trainer, el tipo general del IVA en Península y Baleares es el 21 %.
Es la hipótesis de cálculo para este software, pendiente de verificar con
la asesoría junto con el ámbito geográfico inicial, Canarias, Ceuta, Melilla
y ventas B2B/B2C fuera de ese territorio. Los servicios electrónicos y las
ventas a consumidores de otros Estados de la UE tienen reglas de localización
propias y, cuando corresponda, pueden declararse mediante OSS.
[AEAT: tipos de IVA](https://sede.agenciatributaria.gob.es/Sede/iva/calculo-iva-repercutido-clientes/tipos-impositivos-iva.html) ·
[AEAT: servicios electrónicos](https://sede.agenciatributaria.gob.es/Sede/iva/iva-comercio-electronico/iva-telecomunicaciones-servicios-electronicos.html) ·
[AEAT: ventanilla única](https://sede.agenciatributaria.gob.es/Sede/iva/iva-comercio-electronico/cuestiones-generales.html).

### Decisión comercial de precios de Trainer

El 28/12/2026 se confirman los importes v4 como precios finales, con IVA
incluido cuando corresponda. La última columna compara el escenario descartado.
El ejemplo supone un IVA del 21 % y redondeo por factura.

| Plan | Precio v4 | Base si incluye IVA | Total si se añade IVA |
| --- | ---: | ---: | ---: |
| Básico 5 | 12,90 € | 10,66 € | 15,61 € |
| Profesional 5 | 19,90 € | 16,45 € | 24,08 € |
| Completo 5 | 24,90 € | 20,58 € | 30,13 € |
| Completo 10 | 35,90 € | 29,67 € | 43,44 € |
| Completo 50 | 93,90 € | 77,60 € | 113,62 € |
| Completo 100 | 138,90 € | 114,79 € | 168,07 € |

La base de IVA no representa el beneficio: todavía deben descontarse
comisiones, costes de servicio e impuestos sobre resultados. La oferta personal
Pro mantiene sus importes generales de 3,99 €/mes y 39,99 €/año, con 34,95 €/año
para la tarifa especial acreditada, pendiente de resolver Apple.

## 3. Facturas y configuración de Stripe

Tras decidir titular, territorio y tratamiento de precios:

1. Verificar los datos fiscales del vendedor y su registro tributario. Elegir
   el código de producto fiscal adecuado para el software y la estrategia de
   cálculo de impuestos. Comprobar si Stripe Tax es la opción apropiada.
2. Recoger únicamente los datos necesarios para facturar: identidad, dirección
   fiscal y NIF/NIF-IVA cuando corresponda. Diferenciar particular y profesional
   y comprobar la validez del tratamiento intracomunitario.
3. Emitir facturas con numeración, fechas, identificación fiscal, descripción,
   base, tipo, cuota y total. Preparar rectificaciones por devoluciones y la
   conciliación contable de disputas conforme a su naturaleza. Exportar a la
   asesoría las facturas, ingresos, comisiones y liquidaciones de cada canal.
4. Confirmar con la asesoría si el sistema de facturación elegido satisface
   las obligaciones españolas de facturación, incluida la próxima factura
   electrónica B2B y el reglamento de sistemas informáticos de facturación.
   Un PDF descargado de Stripe por sí solo no acredita todos esos requisitos.
   Revisar plazos actuales según el RD 238/2026, el RDL 43/2026 y sus normas
   de desarrollo. [Facturación AEAT](https://sede.agenciatributaria.gob.es/Sede/iva/factura-electronica/cuestiones-generales/quienes-estan-obligados-que-operaciones-incluyen.html) ·
   [RD 238/2026](https://boe.es/buscar/doc.php?id=BOE-A-2026-7295) ·
   [RD 1007/2023 actualizado](https://www.boe.es/eli/es/rd/2023/12/05/1007/con).
5. Versionar el catálogo y el contrato fiscal en Dev. El conciliador actual
   `paidPeriod` valida exactamente el importe de la oferta contra factura y
   PaymentIntent. Antes de activar impuestos debe validar también base,
   impuesto, total y prorrateo de factura, sin relajar la comprobación de
   precio, comprador y procedencia del pago. Probar alta, renovación, cambios,
   reembolso y contracargo con impuestos en Sandbox y verificar factura.

[Stripe: facturas e impuestos](https://docs.stripe.com/tax/invoicing) ·
[Stripe: identificación fiscal en facturas](https://docs.stripe.com/tax/invoicing/tax-ids).

## 4. Borrador de condiciones de contratación

Texto de trabajo sujeto a aprobación y revisión legal. Pendiente completar
la identificación del vendedor, ámbito territorial, datos de contacto y
fecha de vigencia. Debe publicarse de forma accesible antes de contratar y
conservarse la versión aceptada y su confirmación al cliente.

**Servicio y precios.** EntrenaOP ofrece funciones de preparación física,
planificación y seguimiento deportivo, con acceso gratuito y suscripciones de
pago. Las prestaciones, importes, impuestos aplicables, cupo y periodicidad se
mostrarán antes de contratar. Las promociones se regirán por los plazos, cupos,
elegibilidad y precio de renovación indicados en cada oferta.

**Suscripción y renovación.** La contratación activa las prestaciones del plan
durante el periodo cuyo pago se haya confirmado. La suscripción se renueva
automáticamente según lo indicado al contratar. Podrá cancelarse la próxima
renovación desde la gestión de suscripción del canal de compra. Tras cancelar,
se conserva el acceso pagado hasta su vencimiento, salvo que corresponda una
resolución o devolución anterior.

**Tarifas especiales.** La tarifa especial anual se ofrece a cuentas con la
acreditación correspondiente aprobada. Su renovación y las condiciones de
vigencia se comunicarán antes de contratar. Si hubiese cambios en el precio o
la elegibilidad se informará al cliente conforme al contrato y a las reglas
del proveedor. Confirmar el procedimiento para mantener o retirar la tarifa
cuando deje de cumplirse la condición y el proveedor ya tenga una suscripción
activa; Apple está pendiente de resolución.

**Cambios de Trainer.** La ampliación de prestaciones o capacidad mostrará
antes de confirmarse el importe aplicable al periodo restante. Las reducciones
se aplicarán en la fecha acordada, respetando los alumnos activos. No se permite
reducir el cupo contratando menos plazas que alumnos activos. La salida de un
alumno o el vencimiento del plan conserva su historial de entrenamiento según
las reglas del servicio y la normativa aplicable.

**Impagos y devoluciones.** Ante un pago rechazado el cliente podrá gestionar
su método de pago y resolver la incidencia. El acceso incluido se mantiene
durante la vigencia ya pagada y puede finalizar al vencer si no se confirma la
renovación. Las devoluciones y contracargos se tratarán según el importe,
periodo y resolución acreditados, respetando los derechos legales del cliente.
Las solicitudes se canalizarán por el proveedor de compra o por EntrenaOP,
según corresponda. Se revisarán de forma individual los cobros duplicados,
errores de facturación y problemas de prestación. Las compras independientes
de Pro y los accesos gratuitos tienen su propia vigencia.

**Desistimiento y conformidad.** Cuando el comprador tenga la condición de
consumidor, se facilitará la información y el mecanismo de desistimiento que
procedan. Como regla general en contratos a distancia existe un plazo de 14
días naturales, sujeto a las excepciones legales y a las condiciones de
ejecución del servicio. No se utilizará una renuncia genérica al desistimiento
por iniciar el acceso. Los derechos derivados de la falta de conformidad del
servicio digital se mantienen. Confirmar la aplicación de los artículos
97–108 y 114 y siguientes del RDL 1/2007 a cada circuito. Para contratación
de consumidores en interfaces en línea, verificar el requisito de función de
desistimiento directa aplicable desde el 25/01/2027, incluido acuse duradero.

**Preparación deportiva.** El usuario controla el esfuerzo y adapta la
ejecución a sus circunstancias personales. EntrenaOP ofrece apoyo a la
preparación y seguimiento deportivo. El espacio de entrenador permite gestionar
la relación y el trabajo asignado a sus alumnos conforme a los permisos
vigentes. Las responsabilidades de las partes se definirán según el servicio
efectivamente ofrecido, preservando los derechos que resulten obligatorios.

**Soporte y reclamaciones.** El cliente podrá contactar con
ayuda@entrenaop.es para consultas, incidencias y reclamaciones. Se indicará la
vía correcta de gestión de compra, factura, desistimiento o devolución según
el canal utilizado; el mecanismo de soporte se publicará en la web y la app.

Fuentes de la revisión: [RDL 1/2007, texto consolidado](https://www.boe.es/buscar/act.php?id=BOE-A-2007-20555) ·
[Ley 34/2002, LSSI, artículos 10 y 27–28](https://www.boe.es/buscar/act.php?id=BOE-A-2002-13758) ·
[RDL 44/2026, actualización del desistimiento](https://www.boe.es/eli/es/rdl/2026/11/24/44).

## 5. Documentación necesaria para publicar

| Entregable | Estado | Falta |
| --- | --- | --- |
| Aviso legal | Borrador web | Nombre legal completo, NIF, domicilio, revisión y publicación |
| Condiciones generales de uso | Borrador web; app en beta | Revisión y versión definitiva para las aplicaciones |
| Condiciones de Pro | [Aceptación y ayuda por tienda en Dev](#condiciones-de-pro-en-desarrollo) | Confirmar vendedor, renovación especial, reglas y ejercicio del desistimiento según tienda |
| Condiciones de Trainer | [Ensayo de aceptación y desistimiento](TRAINER_COMMERCIAL_CONTRACT.md#contratación-de-prueba) | Validar impuestos y facturación, confirmación duradera, archivo, cambios y reclamaciones en la contratación real |
| Privacidad web / app / Trainer | Borrador web | Contrastar responsables y encargados, bases jurídicas, consentimientos específicos, plazos, proveedores y transferencias. Revisar métricas que revelen salud, permisos Garmin/Apple Health, relación entrenador-alumno y acreditación especial |
| Privacidad profesional | Modelo de encargo y ficha individual en el [borrador web](WEBSITE.md) | Confirmar roles por operación, salvaguardas, subencargados, ubicaciones, transferencias, plazos y devolución. Formalizar el acuerdo cuando proceda |
| Cookies y almacenamiento | Web estática revisada | Sin analítica, cookies ni almacenamiento persistente en los scripts de la web. Inventariar las tecnologías del destino de alojamiento y las aplicaciones, y solicitar consentimiento cuando proceda |
| Aceptación y evidencia | Versión voluntaria de cuenta, aceptación de Pro por tienda y doble aceptación de Trainer | Condiciones definitivas de contratación, consentimientos diferenciados cuando proceda, confirmación y ejercicio de derechos |

[RGPD](https://eur-lex.europa.eu/legal-content/ES/TXT/?uri=CELEX%3A32016R0679) ·
[AEPD: información y privacidad en aplicaciones móviles](https://www.aepd.es/guias/nota-tecnica-apps-moviles.pdf).

### Contraste de la política con las prestaciones de EntrenaOP

La política web detalla ahora preparación adaptativa y baremos, contacto y
seguimiento profesional, directorio, Salud de Apple, Garmin Connect y la beta
Connect IQ, acreditación especial, atención al usuario y solicitud de supresión
por correo. Se conserva el aviso propio de Connect IQ ya publicado en Dev y
se distingue la retirada de acceso del borrado de entrenamientos o copias del
proveedor. El enlace `privacy/index.html#eliminar-cuenta` conduce al contacto
para solicitar la supresión. El borrador del 28/12/2026 ya explica la baja
desde Ajustes y Trainer y enlaza el
[portal de baja y justificante](https://trainer.entrenaop.es/#/account-deletion)
de EntrenaOP. Antes de publicar, comprobar el enlace sin la app instalada,
concretar los plazos y revisar el tratamiento del historial de terceros.
[Contrato y pruebas](ACCOUNT_DELETION.md).

### Condiciones de Pro en desarrollo

La versión `pro-dev-1` se presenta con el precio de la oferta antes de
pasar a la tienda desde la app. Abarca planes normales, tarifa acreditada
y canje promocional. Reservar un código no inicia el pago. El texto y las
instrucciones se versionan en Git en `pro_contract_dialog.dart` y
`pro_contract_terms.dart`. Cambiar el contenido contractual requiere
otra versión y actualizar la lista de versiones admitidas en el servidor.

La primera aceptación por cuenta, tienda y versión queda en
`profile_private.pro_terms` y se elimina con la cuenta de prueba. Indica
aceptación previa, incluso si se cancela el diálogo de compra. No prueba
pago, importe, ni renuncia a derechos. La tienda puede tramitar cambios o
canjes fuera de la app. El registro no concede Pro ni impide restaurar
compras. Sigue pendiente definir la conservación y entrega de documentos
definitivos, validar vendedor y clasificación del producto por territorio.

Desde Mi suscripción se puede consultar el texto y cambiar la tienda
propuesta por el último recibo. La app muestra cómo presentar la declaración
y facilita un modelo copiable. La tienda recibe la solicitud y emite el acuse.
Verificar en dispositivos el historial de [Apple](https://www.apple.com/legal/internet-services/itunes/es/terms.html)
y el [formulario de Google](https://support.google.com/googleplay/contact/withdrawal_form?hl=es),
que puede redirigir a ayuda. Las [condiciones de Google Play](https://play.google.com/intl/es_es/about/play-terms/index.html)
recogen vías alternativas. Reembolso, cancelación y desistimiento se tratan
por separado. En pruebas, los pedidos simulados pueden faltar en el historial real.

## Aceptación en desarrollo

La app y Trainer muestran los [textos comunes](../packages/trainer_access/lib/legal/documents.dart)
desde el registro. En Ajustes → Condiciones de uso o Mi cuenta → Condiciones
de uso se ofrece aceptar voluntariamente `pruebas-2026-12-28-v1`. No se
registra la lectura de la política de privacidad. La aceptación se refiere
exclusivamente al texto mostrado en las aplicaciones. No abarca los borradores
web, la compra, el tratamiento de datos de salud ni el encargo profesional.

La primera confirmación fija la fecha de servidor para la cuenta y versión.
La operación comprueba sesión, identidad, segundo factor si existe y versión.
Una petición repetida conserva la fecha original. La baja de Auth retira el
registro de prueba. No se guardan IP, dispositivo ni correo en esta tabla.
Si cambia el contenido contractual, conservar la revisión anterior en Git,
actualizar la versión en Dart y SQL, mostrar los cambios y pedir una nueva
aceptación. Una versión desconocida no genera una aceptación.

La información actual se refiere a la fase de pruebas. Sustituirla
por la versión definitiva al abrir el servicio, alinear los enlaces y
declaraciones de privacidad en ambas tiendas y probar el flujo de aceptación
y retirada de permisos. Mantener fuera de Git los datos del titular usados
para generar la web según `website/next/README.md`.

El texto no acredita los controles que todavía deben contrastarse antes de la
apertura: consentimiento explícito cuando corresponda a datos de salud,
acceso y conservación de información con preparadores, encargo y transferencias
de proveedores, plazos de conservación, revocación externa al borrar cuenta y
supresión de datos correspondientes. El aviso beta de Connect IQ permanece en
su ámbito de Dev. [Integraciones](DEVICE_INTEGRATIONS.md) ·
[Conexión Garmin](DEVICE_GARMIN_CONNECT.md) ·
[Apple: requisitos de revisión](https://developer.apple.com/app-store/review/guidelines/) ·
[Google Play: eliminación de cuentas](https://support.google.com/googleplay/android-developer/answer/13327111?hl=es).

Javier desea proteger su domicilio y número de DNI. El artículo 10 LSSI exige
la identificación fiscal y un domicilio o dirección válida en las condiciones
que señala. Apple admite apartado postal para la información pública del
comerciante individual con documentación justificativa; Google Play monetizado
publica la dirección del perfil legal de pagos. La validez de una dirección
profesional y la identificación del titular deben resolverse antes de publicar
los datos comerciales. [LSSI](https://www.boe.es/buscar/act.php?id=BOE-A-2002-13758#a10) ·
[Apple](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements/) ·
[Google Play](https://support.google.com/googleplay/android-developer/answer/13634081).

## 6. Secuencia de cierre

- [x] Importes finales de Trainer con IVA incluido cuando corresponda.
- [x] Titular y compatibilidad comunicados por Javier.
- [ ] Asesoría fiscal con régimen, territorio, fecha de inicio y requisitos de
  facturación definidos.
- [ ] Validar borrador y completar aviso legal y políticas de cada producto.
- [ ] Probar fiscalidad y facturación de Trainer en Dev, con los importes
  decididos, conciliación con impuestos y pruebas de regresión.
- [ ] Preparar aceptación y documentación accesible, comprobar derechos del
  usuario y los enlaces en la web, la app y Trainer.
- [ ] Resolver Apple y verificar el precio especial únicamente con las cuentas
  elegibles antes de la apertura comercial.
- [ ] Revisar el estado final de todo el lanzamiento con Javier y activar
  los cobros reales únicamente con su autorización expresa.
