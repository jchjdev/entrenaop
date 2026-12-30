# Registro de decisiones vigentes

**Alcance del primer lanzamiento · 30/12/2026.** Javier confirma que las
seis ampliaciones del [plan posterior al lanzamiento](ROADMAP.md#después-del-lanzamiento)
pueden esperar. Se priorizan estabilización, preparación local de producción
y fichas de las tiendas. Sin activar cobros, desplegar producción ni enviar
a revisión en esta fase.

**Seguridad antes del lanzamiento — 30/12/2026.** Javier solicita una
[revisión defensiva integral](audits/security-2026-12-30.md), comenzando
por la web pública y Hostinger, seguida por las aplicaciones, Supabase,
autenticación, permisos, pagos, Garmin y Bunny. Priorizar por riesgo,
documentar evidencias y preservar Clean Architecture. No contratar
servicios adicionales ni modificar producción sin autorización expresa.
Una comprobación local o de Dev no acredita producción.

**CDN y cabeceras — 30/12/2026.** Javier autoriza revisar en modo lectura
la sesión de Hostinger, la entrega de contenido y las respuestas públicas.
Consultar antes de cualquier intervención en producción, incluida una
purga. [Estado de las tres webs y límites](audits/security-2026-12-30.md#sexta-etapa).

**Acceso al alojamiento — 30/12/2026.** Javier confirma que tiene activada
la verificación en dos pasos de Google y reconoce las sesiones. Solicita
continuar la revisión de Hostinger y las cabeceras y consultarle antes de
tocar producción. [Revisión por dominio](audits/security-2026-12-30.md#quinta-etapa--acceso-y-aislamiento-por-dominio).

**Protección del alojamiento — 30/12/2026.** Javier activa el MFA de
Hostinger y autoriza conservar fuera de `public_html` los tres ZIP de
publicación históricos y la antigua portada, en la carpeta privada
`web-releases/`, sin borrarlos. Autoriza también invalidar la caché del
dominio público para retirar las copias antiguas. Los futuros archivos de
publicación se conservan fuera de la raíz servida. Esta autorización no
abarca la eliminación de revisiones de los portales, otros cambios en
producción ni DNS. [Evidencias y límites](audits/security-2026-12-30.md#tercera-etapa--mfa-y-retirada-autorizada-30122026).

**Web pública · 29/12/2026.** El acceso a Administración se realiza por
separado. La [web informativa](WEBSITE.md) no debe enlazar el panel.
La cabecera de la portada usa el logotipo ampliado sin corredor con el
lema «Preparación física para oposiciones». El acceso y el registro de la
app del deportista comparten la misma variante. Se conserva el logotipo
compacto en las demás pantallas y en el pie de la web.
En la política se conservan el nombre y el correo de EntrenaOP ya
publicados para Garmin. No incorporar el domicilio particular.
Hasta el lanzamiento, las páginas públicas de la prueba describen las
prestaciones sin mostrar tarifas ni ofrecer contratación. Los importes
se mantienen en la configuración comercial.

**Conservación y baja · 29/12/2026.** Javier delega la elección de plazos
y su automatización. La referencia pública del [justificante](ACCOUNT_DELETION.md)
caduca a los 180 días de completar la baja. Se programan [revisiones](RETENTION_REVIEW.md)
mensuales de moderación a los doce meses y de archivos de compras de bajas
a los seis años. La revisión respeta los bloqueos y no elimina los archivos.
Para publicar el [portal](PORTAL_RELEASE.md) se comprobará que utiliza el
mismo entorno que la aplicación.

**Prueba cerrada de Android · 29/12/2026.** Preparar la versión 130 en
Alpha para España. Javier coordina el grupo y calcula que faltan unas
tres personas. No iniciar el reclutamiento desde el proyecto. Esperar a
que estén listos los vídeos antes de enviar a revisión, distribuir la
versión o invitar a participantes. [Seguimiento](GOOGLE_PLAY_CLOSED_TEST.md).
Se mantiene la dirección del perfil sin cambios. Javier confirma la
condición de comerciante para la app y autoriza publicar como contacto
de soporte solo ayuda@entrenaop.es y https://entrenaop.es/. Esta decisión
no autoriza trasladar los datos del perfil a la web.

**Edad mínima · 29/12/2026.** Javier limita EntrenaOP y Trainer a personas
de 18 años en adelante, incluidos los alumnos invitados. Se sustituye el
criterio anterior de 16–17. Aplicar en [web](WEBSITE.md), tiendas, altas y
fecha de nacimiento. La declaración no prueba identidad. Preservar historiales
y acceso a la baja. [Activación por etapas](GOOGLE_PLAY_CLOSED_TEST.md).

**Pro individual · condiciones de prueba.** Antes de iniciar la compra
desde la app, incluida una promoción, se solicita aceptación expresa de
Pro. Se conserva la primera fecha por cuenta, versión y tienda. Consultar
derechos, restaurar compras y gestionar la renovación siguen disponibles
sin aceptar. El desistimiento se dirige a la tienda de origen. La respuesta
verificada del proveedor determina el acceso.
[Alcance](COMMERCIAL_LAUNCH_READINESS.md#condiciones-de-pro-en-desarrollo).

**Trainer · contratación de prueba y desistimiento.** Antes de abrir un
pago de Trainer se aceptan por separado las condiciones comerciales y el
encargo de tratamiento. La aceptación voluntaria de la cuenta compartida
no cubre ninguna de las dos. Registrar la declaración de desistimiento y
dar justificante sin decidir automáticamente su procedencia ni modificar
el cobro. [Alcance del ensayo](TRAINER_COMMERCIAL_CONTRACT.md#contratación-de-prueba).

**Condiciones de prueba · 28/12/2026.** La cuenta compartida dispone de
lectura pública previa al registro y aceptación explícita opcional desde la
cuenta autenticada. La versión y fecha de prueba nunca conceden compras,
permisos de salud o derechos profesionales. Mantener disponibles el historial
y la baja aunque no se acepte. La contratación comercial necesita su propio
recorrido. [Alcance](COMMERCIAL_LAUNCH_READINESS.md#aceptación-en-desarrollo).

**Precios y web · 28/12/2026.** Básico, Profesional y Completo conservan
los importes del catálogo v4 como precios finales con IVA incluido cuando
corresponda. La tarifa especial se comunica de forma discreta, con detalles
de acreditación en el contacto individual. No publicar datos personales del
titular ni buscar un domicilio alternativo. La identificación exigible queda
sin resolver. Se mantienen los cobros en pruebas.
[Condiciones](COMMERCIAL_LAUNCH_READINESS.md) · [Web](WEBSITE.md).

**Bajas automáticas · 28/12/2026.** Javier autoriza publicar las interfaces
de Trainer y Admin y activar el procesamiento cada dos minutos en desarrollo.
Se mantiene la espera mínima de dos minutos antes del primer intento. La
publicación comercial y la activación en producción quedan fuera de esta entrega.
[Procedimiento](ACCOUNT_DELETION.md).

**Eliminación de cuenta · 23/12/2026.** Javier solicita un recorrido de
eliminación de cuenta tanto en la app del deportista como en Trainer, con
Clean Architecture y verificación previa a cualquier subida. Se adopta una
solicitud única por identidad, confirmada por su titular, con MFA cuando
está habilitado, procesamiento servidor y justificante sin datos personales.
Javier confirma que la eliminación de un preparador termina su servicio y
las próximas renovaciones, conservando el historial de sus alumnos. No se
emiten devoluciones automáticas del periodo ya pagado; se atenderán las
devoluciones que correspondan legalmente.
Javier insiste en que la retirada de una cuenta no afecte al historial de
otra persona. La identidad histórica conserva únicamente la referencia de
perfil necesaria para sus consumidores, sin credencial Auth ni acceso. Las
versiones y los resultados de terceros se conservan, y las consultas
históricas mantienen su contrato. Las fotos históricas se conservan en copias
privadas verificadas sin propietario personal, con la misma autorización que la
referencia original. Los vídeos de técnica pertenecen al alumno que los creó,
incluso si termina el servicio del preparador. Toda confirmación externa
pendiente o compartida permanece en revisión.
No se publica una versión parcial.
[Contrato y estado](ACCOUNT_DELETION.md).

**Privacidad ajustada al producto · 23/12/2026.** Javier confirma que las
condiciones de EntrenaOP deben redactarse a partir del servicio propio y de
sus integraciones, incluida Garmin, usando las referencias de mercado como
orientación de estructura. Expresa su preocupación por la publicación de su
DNI y domicilio particular. Se mantiene pendiente decidir una identificación
legal válida y verificar su tratamiento en las tiendas; no se incorporan datos
personales a Git. [Preparación comercial](COMMERCIAL_LAUNCH_READINESS.md#5-documentación-necesaria-para-publicar).

**Preparación de web y condiciones · 23/12/2026.** Javier solicita dejar
preparada la web y sus textos legales mientras se resuelve Apple. La entrega
informativa se prepara con la descarga y suscripciones pendientes de apertura.
Los datos de identificación legal se completarán localmente antes de publicar.
La documentación definitiva de contratación, fiscalidad y aceptación en las
aplicaciones queda pendiente. [Web pública](WEBSITE.md#preparación-legal-e-informativa--23122026).

**Titular y compatibilidad comercial · 23/12/2026.** Javier confirma que
será el titular a título personal y comunica que ha consultado y obtenido
autorización de compatibilidad. Prefiere aplazar las gestiones fiscales y de
facturación. Las obligaciones aplicables y el inicio de la actividad siguen
pendientes de concretarse antes de abrir ventas reales.
[Preparación comercial](COMMERCIAL_LAUNCH_READINESS.md#1-titular-y-alta-de-la-actividad).

**Ensayo de renovación y contracargos Trainer · 23/12/2026.** Javier autoriza
terminar los ensayos de renovación y disputas en Stripe Sandbox. Para ese
entorno se aplica suspensión reversible de la cobertura vigente ante una
disputa íntegra de la factura ordinaria; si se gana, se restaura solo la
vigencia pagada que corresponda, y si se pierde se conserva la suspensión.
Avisos preliminares, importes parciales, prorrateos y periodos históricos se
registran para revisión. Se conservan recibos, vínculos y fuentes independientes.
Renovación fallida y recuperación, y ambos desenlaces de contracargo acreditados
con avisos reales de Sandbox. Fiscalidad y condiciones de venta siguen pendientes.
[Contrato y evidencias](TRAINER_COMMERCIAL_CONTRACT.md#renovación-y-contracargos-en-stripe-sandbox--23122026).

**Tarifas Trainer v4 · 23/12/2026.** Javier aprueba Básico y Profesional de v3
y la nueva cuota de Completo (24,90/35,90/53,40/93,90/138,90 EUR mensuales para
5/10/20/50/100 plazas), con precio marginal entre cupos. Autoriza configurar
Stripe de pruebas y ensayar el impago y la devolución. Conserva contratos
históricos, precios unitarios y el extra de directorio. Fiscalidad y ventas
reales pendientes. [Tarifas aprobadas](TRAINER_PRICING_DRAFT.md#tarifas-aprobadas-para-el-catálogo-de-pruebas-v4--23122026).

**Ensayo de devoluciones Trainer · 23/12/2026.** En el circuito de pruebas
autorizado por Javier, se conserva la evidencia de devoluciones completadas
separada del pago. La devolución íntegra de una factura ordinaria vigente
retira su cobertura; una devolución parcial o de prorrateo queda registrada
sin retirar automáticamente otra cobertura. Las compras independientes y el
historial sobreviven, y una factura posterior válida puede recuperar acceso.
La renovación se gestiona por separado. Condiciones de venta y disputas
pendientes. [Contrato y aceptación](TRAINER_COMMERCIAL_CONTRACT.md#impago-recuperación-y-devolución-de-pruebas--23122026).

**Grupo propio de tarifa especial Apple · 21/12/2026.** Javier confirma en
TestFlight que la hoja de gestión del grupo general ofrece la anualidad militar
a una cuenta no acreditada y aprueba separar el producto en Apple. La tarifa
mantiene 34,95 EUR de renovación anual. EntrenaOP comprueba la acreditación al
contratar y la presencia de cualquier suscripción personal vigente, incluida la
del Apple Account local, antes de abrir un nuevo cobro. Apple permite cobros
independientes por grupo, por lo que la prueba de cambios, resuscripciones desde
el historial y ausencia de doble cobro queda como requisito de aceptación antes
de vender. El identificador anterior se conserva para transacciones existentes.
[Contrato y verificación](PRO_LAUNCH.md#cierre-de-incidencias-de-pago--21122026).

**Retirada definitiva del producto Apple anterior · 22/12/2026.** La hoja
nativa sigue listándolo incluso tras retirar su disponibilidad y repetir con
una cuenta Sandbox dedicada. Javier autoriza eliminar exclusivamente el
producto Apple `6849808387` (`entrenaop_pro_military_annual`), nunca publicado
para venta real y sin períodos de prueba vigentes. Se conserva el identificador
histórico en la conciliación y en RevenueCat, el producto Google y las dos
modalidades ordinarias. El único producto Apple de tarifa especial vigente es
`entrenaop_pro_military_annual_apple` en su grupo propio. Pendiente aceptación
física tras la propagación de Apple.

**Pruebas nativas de iOS a distancia · 21/12/2026.** Para terminar las pruebas
de cobros rechazados, recuperación y devolución solicitadas por Javier con el
iPhone fuera del alcance de Xcode, se habilita una configuración específica para
TestFlight interno. Dev requiere que StoreKit verifique el entorno Sandbox antes
de inicializar el SDK de compras; las compilaciones habituales conservan el
modo anterior. No se habilita producción ni se otorga acceso desde el cliente.
[Configuración y verificación](IOS_DEVELOPMENT.md#pruebas-nativas-de-compra-en-una-beta-interna).

**Horizonte deportivo · 21/12/2026.** Javier concreta el objetivo a largo plazo:
dar cobertura a las oposiciones y accesos de las Fuerzas Armadas, Guardia Civil
y Policía Nacional (CNP). La expansión se realizará por preparaciones y pruebas
oficiales verificadas, conservando el alcance de las entregas iniciales y la
prioridad de mejorar el motor adaptativo. [Producto](PRODUCT.md).

**Estrategia comercial de Trainer · 21/12/2026.** Javier prioriza una entrada
asequible para captar preparadores y pide mejorar sustancialmente el motor
adaptativo antes de convertirlo en asistente profesional. Los cobros del alumno
al preparador serán una prestación voluntaria. Se estudiarán la identidad de
marca dentro de EntrenaOP y una cuota plana para carteras grandes, sin fijar
aún precios, umbrales, derechos de marca ni capacidad ilimitada.
[Tarifas](TRAINER_PRICING_DRAFT.md), [desarrollo de Trainer](TRAINER_APP.md),
[cobros opcionales](TRAINER_PAYMENTS.md).

**Tres planes profesionales · 21/12/2026.** Javier confirma mantener Básico,
Profesional y Completo, terminar sus prestaciones y probar el circuito antes
de activar pagos reales. Solicita revisar las tarifas. Pro personal del
preparador se incluye en Profesional y Completo; Completo cubre Pro autónomo
de los alumnos externos activos. Javier confirma que ningún plan podrá
contratarse o reducirse por debajo del número de alumnos activos, con reserva
de la capacidad de destino cuando se confirma una reducción. Sustituye la
regla anterior que permitía dejar alumnos por encima del cupo nuevo. El acceso a Pro se
deriva de la cobertura pagada y conserva las fuentes personales independientes.
Importes definitivos y aceptación del recorrido pendientes.
[Catálogo y revisión](TRAINER_PRICING_DRAFT.md).

**Resuscripción militar en Google Play · 21/12/2026.** Javier confirma
desactivar la nueva contratación desde la gestión externa de suscripciones
de Google Play después de cancelar o caducar el plan militar. Las cuentas
acreditadas podrán adquirirlo de nuevo desde EntrenaOP, con la comprobación
habitual de elegibilidad. Se mantiene la renovación automática de las compras
militares vigentes. [Contrato](PRO_LAUNCH.md).

**Aviso de solicitudes militares en ADMIN · 21/12/2026.** Javier solicita
un globo en «Cuentas y Pro» con el número de solicitudes pendientes para
identificarlas desde cualquier sección. El recuento se actualiza al entrar,
periódicamente y cuando se actualiza o tramita la bandeja. Solo se consulta
con los permisos comerciales correspondientes. [Producto](PRODUCT.md#posible-descuento-militar--com-005--10102026).

**Campañas desactivadas y distintivos de cuenta · 20/12/2026.** Javier confirma
que al desactivar una campaña debe desaparecer de Promociones. El servidor
oculta las campañas desactivadas de la consulta del deportista y bloquea
su contratación desde EntrenaOP, aunque ya haya una reserva. La reserva
se conserva para una posible reactivación y las compras confirmadas mantienen
su vigencia. Los códigos nativos de Apple ya entregados se gestionan también
en la tienda. ADMIN distingue claramente el estado desactivado y muestra,
junto al correo, el acceso profesional y la acreditación militar vigente.
[Contrato](PRO_LAUNCH.md).

**ARCH-001 · Auditoría transversal · 20/12/2026.** Javier pide cerrar la
revisión de Clean Architecture antes de añadir funcionalidades. Se confirma
la reutilización de reglas, contratos y creadores comunes a las tres apps.
Se separan las fronteras de persistencia y presentación localizadas en la
auditoría, se protegen las dependencias directas y transitivas del dominio
y se conserva el comportamiento y los contratos existentes. Las nuevas
funcionalidades deberán superar las comprobaciones de arquitectura junto
con las pruebas pertinentes. [Auditoría](audits/CLEAN_ARCHITECTURE_2026_12_20.md).

**Contacto directo y espacio profesional móvil · 20/12/2026.** Javier pide
invitar como alumno a un contacto aceptado desde la misma conversación, sin
introducir su correo. La invitación se asocia a la cuenta del contacto y la
aceptación sigue siendo explícita; se conservan cupos, MFA y el historial de
mensajes. El espacio profesional del móvil ofrece la bandeja de contactos,
solicitudes pendientes y avisos agrupados. El primer envío explica que solo
se puede mandar un mensaje mientras el preparador decide y orienta sobre qué
contar. Se mantiene Clean Architecture, con el puerto de dominio, el adaptador
de persistencia y la presentación separados y permisos en el servidor.
[Contrato](TRAINER_PLATFORM.md#contacto-directo-y-avisos-móviles--20122026).

**Detalle y actualización de Mi suscripción · 20/12/2026.** Javier confirma
la contratación de la anualidad militar en Apple. Al volver de la oferta,
Mi suscripción consulta de nuevo el acceso y permite una comprobación
acotada de una confirmación tardía. Muestra también el plan de una compra
vigente y su último importe informado por RevenueCat, actualizado mediante
conciliación de confianza en Dev. La próxima renovación y sus condiciones
se consultan en la tienda de origen. La primera renovación de la anualidad
militar en Apple Sandbox llegó el mismo día a las 20:38:19 UTC por 34,95 EUR
y mantuvo Pro activo. [Producto](PRODUCT.md#posible-descuento-militar--com-005--10102026).

**Presentación de tarifas especiales · 20/12/2026.** Javier pide que los
accesos de Ajustes y Pro se denominen «Promociones». El canje de códigos es
la opción principal; la acreditación militar se consulta al desplegar
«Tarifas especiales» y su importe se muestra tras autorizar la cuenta.
Dentro del desplegable se especifica que la acreditación se dirige a miembros
de las Fuerzas Armadas y que el correo institucional debe ser militar. Javier
confirma que también admite reservistas, sin añadir distinciones al texto visible.
En el borrador de correo de acreditación se indica que, si falta correo
institucional militar, puede aportar la referencia del BOD sin adjuntar el documento.
Las campañas reservadas o confirmadas se muestran a la cuenta que las canjeó.
En las compras de prueba de Apple, Mi suscripción incluye los pasos alternativos
de gestión desde Ajustes del iPhone, porque la hoja de Apple puede fallar.
[Producto](PRODUCT.md#posible-descuento-militar--com-005--10102026).

**Gestión de suscripción y promociones · 20/12/2026.** Javier pide que
Mi suscripción incluya un acceso directo para gestionar o cancelar las compras
de Pro. La gestión se abre en el proveedor de la compra, mediante la hoja
nativa de Apple cuando procede o el enlace de la tienda correspondiente.
Cancelar la renovación conserva Pro durante su vigencia confirmada; Mi
suscripción vuelve a consultar el servidor al caducar. La pantalla de
promociones utiliza tarjetas separadas, título corto y controles espaciados.
[Producto](PRODUCT.md#posible-descuento-militar--com-005--10102026).

**Campañas de Pro y verificación militar · 20/12/2026.** Javier confirma que
los códigos se destinan a promociones comerciales, mientras la tarifa militar
se concede por acreditación aprobada. Los códigos de la primera prueba militar
dejan de habilitar el precio recurrente, aunque se conserva su historial. La
pantalla Pro vuelve a comprobar la tarifa al regresar a primer plano, durante
su consulta y antes de comprar. Una campaña anual de primera etapa puede
llevar un código compartido y lotes personales, con cupo global, fechas, precio
inicial y de renovación, oferta propia de Apple y Google y confirmación de las
compras por RevenueCat. Las plazas ya reservadas cuentan al suspender la
campaña y durante toda su vida; no se reasignan códigos nativos entregados.
El proyecto sigue en pruebas sin cobros reales. Javier pide además mantener
visible la acción «Retomar mi plan · Pro» mientras consulta su plan guardado.
[Producto](PRODUCT.md#posible-descuento-militar--com-005--10102026).

**Cupo real de campañas promocionales · 20/12/2026.** Javier confirma la
tarifa militar directa asociada a la cuenta y pide que las futuras campañas
puedan limitar los usos de sus códigos de verdad. Cada campaña podrá tener
cupo total compartido entre plataformas, código personal de un uso o código
de campaña con varios usos, vigencia y condiciones de contratación. La
asignación se limitará en el servidor, con una por cuenta, y se distinguirán
los códigos asignados de las compras confirmadas. La recuperación de cupos
deberá respetar la validez de los códigos nativos ya entregados. Queda acordado
el criterio de producto; las campañas generales aún no están implementadas.
[Producto](PRODUCT.md#posible-descuento-militar--com-005--10102026).

**Autorización directa de la tarifa militar · 20/12/2026.** Javier pide
autorizar directamente una cuenta conocida desde su ficha de Admin. Se utiliza
la misma verificación auditada de las solicitudes, incluida la vigencia anual
y el método de acreditación. No concede Pro hasta que se confirme la compra.

**Tarifa militar recurrente y campañas · 20/12/2026.** Javier descarta la
subida automática a 39,99 € después del primer año y las videollamadas para
acreditarse. El deportista solicita la tarifa desde la app y Javier comprueba
la condición manualmente, mediante correo institucional, conocimiento previo
o acreditación limitada a lo imprescindible. Admin aprueba individualmente
o por lotes y registra método, fecha y vigencia de un año; la cuenta muestra
directamente 34,95 €/año, sin intervención adicional ni código de Apple.
El descuento se contrata como una suscripción anual recurrente propia de cada
tienda, conservando el derecho Pro común y el periodo ya pagado. Antes de
producción deben verificarse la visibilidad fuera de la app y las posibilidades
de retirada o cambio de plan cuando caduque la acreditación, especialmente en
Apple, donde no se puede cancelar unilateralmente una suscripción individual.
Los códigos manuales se mantienen como mecanismo excepcional. Javier quiere
también campañas limitadas (primeros usuarios, referidos), cuyos precios,
cupos y condiciones se definirán cuando se creen. No hay venta comercial.
[Producto](PRODUCT.md#posible-descuento-militar--com-005--10102026).

**Canje militar en pruebas · 20/12/2026.** Javier confirma implementar la
emisión manual en Admin y el canje en la app, iniciar las pruebas nativas
y agrupar la siguiente entrega móvil después de validarlas. El código de
EntrenaOP se vincula a una cuenta, caduca a los 30 días y puede invalidarse.
La tienda realiza la compra y RevenueCat confirma el derecho Pro. La primera
prueba es un único periodo anual a 34,95 €, configurado en ambas tiendas;
aún falta acordar y probar la renovación anual del descuento.
No se habilitan cobros comerciales ni la oferta en la app publicada.
[Producto](PRODUCT.md#posible-descuento-militar--com-005--10102026).

**Código promocional militar · 19/12/2026.** Javier propone tramitar el acceso a
la tarifa militar manualmente, mediante solicitud al correo de EntrenaOP con
datos mínimos y envío de un código individual. El importe y la recurrencia
siguen siendo los acordados en COM-005/COM-021. Está pendiente concretar los
datos de la solicitud, la renovación de códigos y el mecanismo de las tiendas.
El código será un medio para ofrecer el precio, sujeto a verificación y a una
compra válida de la tienda. [Producto](PRODUCT.md#posible-descuento-militar--com-005--10102026).

**Precio anual militar de Pro · 19/12/2026.** Javier confirma 34,95 € cada
año mientras se mantenga la condición militar y expresa su preferencia por
evitar solicitar fotografías de la TMI de forma generalizada. Esta decisión
actualiza COM-005 y COM-021. El alcance de beneficiarios, el procedimiento de
acreditación y la forma de renovar el precio en Apple y Google Play continúan
pendientes de acordar y probar. No se autoriza recoger ni almacenar documentos.
[Propuesta y límites](PRODUCT.md#posible-descuento-militar--com-005--10102026).

**Preparación de las compras nativas de prueba · 19/12/2026.** Javier solicita
comprobar compras desde Android e iPhone. Se activan los dos planes de Google Play
para la prueba, tras constatar que el canal de producción aún no está accesible
y que solo el usuario de prueba de Javier está en la lista de licencias de
facturación. La cuenta Sandbox de Apple debe completarla Javier con un correo
y contraseña de prueba. Se mantiene la compilación local debug de Dev para
comprobar los eventos de compra, restauración y caducidad.
[Procedimiento](../tools/payments_dev/README.md#4-aceptación-nativa-completa-pendiente).

**Notificaciones de App Store · 19/12/2026.** Javier completa la autenticación
de RevenueCat y autoriza terminar la conexión. Se configuran y verifican en
App Store Connect las dos direcciones de notificaciones (Sandbox y producción)
con el endpoint de RevenueCat de EntrenaOP. RevenueCat conserva la
conciliación hacia Supabase Dev exclusivamente para Sandbox. Falta observar la
recepción de los eventos de Apple en las pruebas nativas.
[Estado y verificación](STORE_LAUNCH.md#pagos-de-la-app-del-deportista).

**Catálogo nativo de Pro y pruebas de compra · 19/12/2026.** Javier pide
configurar mensual y anual y comprobar el circuito en desarrollo mientras se
cierran las verificaciones de comercio. Se mantienen los precios acordados en
COM-021 (3,99 €/mes y 39,99 €/año). Los dos productos de Apple comparten grupo y
nivel de servicio; los de Play tienen un plan básico mensual o anual por producto.
RevenueCat vincula los cuatro productos a `pro` y a los paquetes de `default`,
conservando Test Store. La disponibilidad inicial de prueba se prepara en España.
Las compilaciones móviles debug Dev pueden seleccionar la clave nativa de su
plataforma. Las compras de tienda requieren una cuenta de prueba de la tienda;
las ventas comerciales continúan pendientes. [Estado y límites](PRO_LAUNCH.md).

**Conexión de las tiendas con RevenueCat · 19/12/2026.** Javier autoriza
conectar Apple y Google Play al proyecto RevenueCat existente y crear un
proyecto de Google Cloud dedicado a compras, `entrenaop-billing`. La cuenta
de servicio de Play queda limitada a EntrenaOP y los permisos de Pub/Sub y
supervisión se circunscriben al nuevo proyecto. Ambos proveedores muestran
credenciales válidas y el evento de prueba de Google llega a RevenueCat.
Se mantiene la autorización de Pro en Supabase y el alcance de pruebas;
los productos, la configuración nativa del cliente y los cobros reales
siguen pendientes. [Estado y verificación](STORE_LAUNCH.md#pagos-de-la-app-del-deportista).

**Beta externa tras validar los intervalos · 19/12/2026.** Javier confirma que
la 126 funciona correctamente y solicita pasar esa misma entrega a las
pruebas externas de TestFlight. Se mantiene la versión visible `1.52.2` y se
prepara la compilación 127 con los servicios Dev y distribución externa.
[Distribución iOS](IOS_DEVELOPMENT.md#testflight-externo-por-invitación).

**Pruebas locales y publicaciones móviles agrupadas · 19/12/2026.** Javier
confirma que las correcciones pequeñas deben probarse en Xcode, Android Studio
o Flutter y que las pruebas internas en TestFlight y Google Play se preparan
por bloques verificados. Las pruebas externas se reservan para versiones
estables acordadas. Los commits cotidianos conservan la numeración cuando
proceda y cada entrega de tienda incrementa la compilación, pudiendo mantener
la versión visible durante las iteraciones de un mismo bloque. Se conserva el
historial de compilaciones anteriores. Actualiza el criterio de versión del
02/11/2026 desde `1.52.2+126`.
[Flujo de pruebas y versiones](APP_BUILD_IDENTITY.md#flujo-de-pruebas-y-versiones--19122026).

**Fases de intervalos en el bloqueo del iPhone · 19/12/2026.** Javier confirma
que los avisos avanzan pero la tarjeta de la 125 conserva la ronda inicial a
cero. La actividad representa el total y los tramos programados con contadores
nativos por fecha, sin depender de un cambio de texto cuando iOS suspende la
app. [Reloj con pantalla bloqueada](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#reloj-con-pantalla-bloqueada).

**Autenticación de distribución iOS · 19/12/2026.** Javier autoriza una
clave de equipo de App Store Connect con rol Administración para estabilizar
la firma y subida desde el Mac mini. Se revoca la clave de Desarrollador tras
comprobar la firma con la nueva. La 125 se sube correctamente por API a
TestFlight interno. La clave privada se guarda exclusivamente en el Mac.
[Procedimiento iOS](IOS_DEVELOPMENT.md#distribución-interna-con-la-api-de-app-store-connect--19122026).

**Tiempo total de intervalos · 19/12/2026.** Javier confirma en su iPhone que
la 124 muestra el tiempo total de la tanda en el bloqueo y avisa fuera de la
app. Se lleva también esa cuenta total al Reloj para consultarla antes y
durante la tanda junto al tiempo de la fase actual.
[Reloj](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#reloj--04112026).

**Reloj con pantalla bloqueada · 19/12/2026.** Javier pide que el cronómetro,
temporizador e intervalos sigan activos al bloquear el móvil y se consulten
desde la pantalla de bloqueo. Se mantiene la medición local y se añade una
actividad en directo en iOS y una notificación en curso en Android, con avisos
de las fases temporales. [Recorrido](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#reloj-con-pantalla-bloqueada).

**Inicio de sesiones e icono de modalidad · 18/12/2026.** Javier confirma
que el texto de inicio debe reflejar que carrera también se puede entrenar
con el GPS del móvil. La previa de biblioteca usa «Empezar sesión» en las
tres modalidades. El registro manual y el inicio con móvil siguen disponibles
en el ejecutor. El icono indica fuerza, carrera o ambas en una sesión híbrida.
[Recorrido](SESSION_CONTROLS_2026_10_08.md#inicio-de-sesiones-e-iconos-de-modalidad).

**Composición de Preparador en la app del deportista · 17/12/2026.** Javier
señala tamaños dispares y saltos entre los filtros. Resumen y Avisos comparten
un selector fijo al principio. Seleccionar una categoría mantiene la posición
de las demás y el contador conserva su visibilidad. Las acciones de búsqueda
y vínculo comparten tratamiento en Resumen.
[Navegación del deportista](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#composición-de-preparador-en-móvil--17122026).

**Gestión de escritorio en ADMIN y ficha pública de Trainer · 17/12/2026.**
Javier señala que las tarjetas de gestión y los formularios se estiran en
pantallas grandes y que las especialidades de la ficha quedan pegadas a sus
acciones. Cuentas, entrenadores e historial usan filas con columnas en
escritorio. El acceso profesional y la ficha pública aprovechan dos columnas
cuando hay espacio. [Composición de escritorio](TRAINER_DESKTOP_2026_10_25.md#gestión-de-administración-y-ficha-pública--17122026).

**Conversación y técnica en Preparador móvil · 17/12/2026.** Javier pide
distinguir por color quién escribe, dar visibilidad al estado «Visto» y
unificar los tamaños y la jerarquía de las acciones. La lectura del vídeo
retira el aviso compartido con Trainer web. El clip sigue disponible para
reproducir y corregir desde la sesión.
[Recorrido profesional](TRAINER_MOBILE_WORKSPACE.md#conversación-y-vídeos-vistos--17122026).

**Tarjeta de carrera al bloquear el iPhone · 17/12/2026.** Javier detecta
que la 119 solo muestra el nombre del tramo. La cuenta atrás conserva el
temporizador de iOS con un ancho acotado y la tarjeta muestra también el
ritmo, la distancia y el tiempo registrado.
[Carrera](SESSION_CONTROLS_2026_10_08.md#voz-y-ritmo-visible).

**Cuenta atrás de carrera en el iPhone bloqueado · 16/12/2026.** Javier
confirma que el calentamiento visible baja de cuatro en cuatro segundos.
La actividad en directo usa el temporizador nativo compartido con fuerza.
Recibe la hora de fin al obtener señal, recalcula al reanudar y muestra el
objetivo del tramo siguiente al cambiar de fase.
[Carrera](SESSION_CONTROLS_2026_10_08.md#voz-y-ritmo-visible).

**Pendientes visibles y destino del aviso · 16/12/2026.** Javier pide
encontrar el aviso sin recorrer las categorías y que tocar la notificación
abra su contenido. Avisos muestra primero los pendientes y el contador de
cada categoría. Una referencia autorizada abre la sesión, programa u otro
recurso correspondiente. Los envíos agrupados sin destino único abren la
bandeja de la categoría cuando se conoce.
[Recorrido](TRAINER_STUDENT_NOTICES.md#pendientes-y-acceso-desde-notificaciones).

**Avisos Android y cuenta atrás en el bloqueo · 16/12/2026.** Javier pide
que los avisos se vean con el móvil bloqueado y que el icono indique que hay
avisos pendientes. Se sincroniza el indicador con la bandeja y los avisos
remotos de Android usan prioridad alta. El tiempo restante de un tramo se
muestra en minutos y segundos en la tarjeta de carrera.
[Avisos](TRAINER_PUSH_NOTIFICATIONS_2026_10_24.md#avisos-android--16122026) ·
[Carrera](SESSION_CONTROLS_2026_10_08.md#voz-y-ritmo-visible).

**Flujos de escritorio de Trainer · 16/12/2026.** Javier pide que los vídeos
nuevos aparezcan donde se gestionan y que Conversaciones aproveche el
escritorio. Vídeos y Revisiones muestran sus propios contadores. El directorio
y el hilo conviven en Conversaciones. Los mensajes enviados van a la derecha y
los recibidos a la izquierda. Los listados de gestión comparten cabecera,
acciones y ancho de trabajo. [Trainer en escritorio](TRAINER_DESKTOP_2026_10_25.md#vídeos-conversaciones-y-listados-de-gestión).

**Avisos visibles y lectura compartida en Trainer · 15/12/2026.** Javier pide
descubrir la actividad de alumnos desde Inicio, Alumnos y su ficha. El
contador va junto a «Alumnos» y el resumen de Inicio se oculta al quedar
sin avisos. Al abrir el detalle se retira el
aviso de todos los accesos, mientras la tarea sigue disponible para revisión o
devolución. [Avisos de alumnos](TRAINER_DESKTOP_2026_10_25.md#avisos-de-alumnos).

**Cuenta y facturación de Trainer en escritorio · 15/12/2026.** Javier pide
que las pantallas de cuenta y suscripción tengan una composición de portal.
Se aplica el aspecto profesional, se agrupan el acceso y la facturación, y
se muestran las opciones de plazas y planes con anchos adaptados a su
contenido. [Diseño de escritorio](TRAINER_DESKTOP_2026_10_25.md#cuenta-y-facturación).

**Revisar sesiones antes de pautar desde el móvil · 15/12/2026.** Javier
confirma que en el espacio del entrenador también debe poder editar una sesión
existente antes de asignarla, como en Trainer web. El editor común guarda
una nueva versión de biblioteca y el formulario selecciona esa versión.
[Recorrido profesional](TRAINER_MOBILE_WORKSPACE.md#editar-una-sesión-antes-de-pautar--15122026).

**Avisos y ajustes en el espacio del preparador · 14/12/2026.** Javier pide
avisos visuales cuando un alumno comparte técnica o termina un entrenamiento,
adaptar pautas desde el móvil y dar a la biblioteca profesional un destino
«Sesiones». En la vista del deportista confirma una campana interactiva con
el color ligado a la activación de avisos en el dispositivo y un contador de
avisos sin leer en el selector de la bandeja.
[Recorrido profesional](TRAINER_MOBILE_WORKSPACE.md#avisos-y-adaptaciones-desde-el-móvil--14122026).

**Acceso directo a avisos y horarios · 14/12/2026.** Tras probar la 113 en el
iPhone, Javier aclara que la campana debe abrir directamente el interruptor de
avisos, los recordatorios y el horario de descanso. «Resumen» y «Avisos»
siguen siendo el selector del seguimiento y la bandeja en Preparador.
En el espacio profesional, «Sesiones» queda entre «Agenda» y «Alumnos».

**Creación de sesiones desde Preparador en el móvil · 13/12/2026.** Javier
confirma que el recorrido se dirige a todos los preparadores habilitados.
«Mis sesiones» abre el creador compartido y guarda en la biblioteca
profesional con la autoridad vigente. La asignación reutiliza la ficha y el
calendario existentes. [Recorrido profesional](TRAINER_SELF_TRAINING.md#crear-y-pautar-desde-el-móvil).

**Identidad de sentadillas en Garmin nativo · 13/12/2026.** La primera prueba
física muestra flexiones y dominadas y deja la sentadilla como «Ir». La
traducción usa el perfil público de cada variante para enviar su identidad
Garmin y reconocerla en FIT. [Integración Garmin](DEVICE_GARMIN_TRAINING.md#sentadillas-en-el-envío-nativo--13122026).

**Autoría de entrenamiento híbrido · 13/12/2026.** Javier confirma
«Entrenamiento híbrido», con acceso «Híbrido» y un icono que combina corredor
y mancuerna. La receta reúne los formatos actuales de carrera y fuerza. En el
reloj, Lap debe avanzar a la estación siguiente y, desde la última, volver a
carrera cuando sea lo pautado. En ADMIN y Trainer se exige el selector compacto
y la edición de cada bloque dentro del espacio de trabajo habitual. Las
tarjetas muestran la pauta y el inspector edita el tramo o el ejercicio
seleccionado. Se repite el intervalo de bloques elegido y un descanso vacío
equivale a cero segundos.
[Creador compartido](WORKOUT_EDITOR_SHARED_2026_10_22.md#entrenamiento-híbrido).

**Ensayo de entrenamiento híbrido en Garmin · 13/12/2026.** Javier prioriza
el reloj para las rondas que alternan carrera y fuerza. Se ensayará primero
el envío nativo al fēnix. Cada estación de fuerza debe poder cerrarse de
forma manual y las repeticiones podrán corregirse en la revisión.
[Criterios del ensayo](WORKOUT_EDITOR_SHARED_2026_10_22.md#entrenamiento-híbrido).

**Avance manual en la carrera guiada · 13/12/2026.** Javier pide que el
botón indique cómo pasar del calentamiento, un descanso o una serie al tramo
siguiente. Muestra «Siguiente tramo» y en el último cambia a «Terminar tramo».
[Recorrido](SESSION_CONTROLS_2026_10_08.md#carrera-guiada-con-el-móvil).

**Mismas tarjetas de Biblioteca también como invitado · 13/12/2026.**
Javier confirma que Sesiones y Ejercicios usan las mismas tarjetas, rótulos
y botones con o sin cuenta. Los botones personales piden cuenta al invitado.
[Diseño](VISUAL_DESIGN.md#tarjetas-compactas-en-biblioteca).

**Preparaciones compartidas con invitados · 13/12/2026.** Javier pide
reutilizar los recorridos existentes. Invitados y deportistas usan la misma
pantalla y el mismo controlador de Preparaciones. La variante invitada
consulta el catálogo. Se comparte la tarjeta de entrada desde Inicio y la
demostración adaptativa de Pro. [Producto](PRODUCT.md#explorar-sin-cuenta).

**Bienvenida y Preparaciones de invitado · 13/12/2026.** Javier pide que
«Entrena» muestre directamente el catálogo con las mismas portadas de
tarjeta. El acceso a un plan adaptativo se identifica como Pro antes de pedir
la cuenta. Inicio explica qué se puede usar como invitado y qué ofrece una
cuenta gratuita. «No volver a mostrar» se guarda en el dispositivo.
[Producto](PRODUCT.md#explorar-sin-cuenta).

**Una entrada para explorar sin cuenta · 13/12/2026.** Javier confirma un
solo acceso de invitado desde el inicio de sesión. El Inicio de invitado
reúne Preparaciones, Biblioteca y el acceso directo a Reloj, Ritmos y TGCF en
la navegación habitual. Cada herramienta vuelve a ese Inicio.
[Producto](PRODUCT.md#explorar-sin-cuenta).

**Visibilidad voluntaria para invitados del directorio · 13/12/2026.** Javier
confirma que cada preparador puede publicar la ficha dentro de la app para
quien entra sin cuenta, con aceptación expresa del alcance. El directorio
web conserva su propia visibilidad y habilitación. Los datos de contacto de
la app se abren con cuenta y correo confirmado. [Contrato](TRAINER_PLATFORM.md#fichas-para-invitados-dentro-de-la-app--13122026).

**Preparaciones y navegación de invitado · 13/12/2026.** El ejemplo del plan
adaptativo lleva al catálogo de Preparaciones. Biblioteca conserva sus programas
guiados. Inicio muestra las herramientas y el acceso a la cuenta. El directorio
ofrece búsqueda anónima cuando hay fichas públicas y enlaza al acceso con cuenta
cuando solo hay fichas de la app. [Producto](PRODUCT.md#explorar-sin-cuenta).

**El invitado entra en la app del deportista · 13/12/2026.** Javier confirma
la navegación habitual, el catálogo editorial real y la demostración de un
plan adaptativo. Entrenar, seguir un programa y crear piden cuenta en el
momento de la acción. [Producto](PRODUCT.md#explorar-sin-cuenta).

**Explorar sin cuenta · 13/12/2026.** Javier confirma un recorrido de
consulta con la selección de Biblioteca, Herramientas y fichas web de
preparadores. Entrenar, crear, guardar y contactar dentro de EntrenaOP piden
cuenta. La prueba se prepara como un cambio independiente de `main`,
reversible con Git y una beta posterior. [Producto](PRODUCT.md#explorar-sin-cuenta).

**Acceso al directorio desde la web · 12/12/2026.** Javier señala que la
maqueta de Deportistas no tiene un acceso al directorio. La portada incorpora
«Buscar preparador» junto a Calculadora TGCF. Abre el directorio web existente.
[Web pública](WEBSITE.md#buscar-preparador-desde-la-portada).

**Biblioteca compacta en tablet · 12/12/2026.** Javier pide acercar los
botones al contenido de las tarjetas de Ejercicios y Sesiones. Las tarjetas
crecen con su contenido y ocupan una fila cuando hay espacio suficiente. En
móvil, Javier pide recuperar la misma altura para la tarjeta oficial y la
personal. Se igualan al contenido de la más alta, también en pantalla dividida.
[Diseño](VISUAL_DESIGN.md#tarjetas-compactas-en-biblioteca).

**Reintentos de publicación en Hostinger · 12/12/2026.** Javier pide corregir
los fallos repetidos de ADMIN y Trainer Dev. Una desconexión FTPS puede hacer
que el siguiente intento agote el tiempo si repite la subida completa. Dentro
de la misma ejecución se reanuda tras los archivos confirmados por Hostinger,
con progreso visible y una comprobación de `main` antes de activar la portada.
[ADMIN Dev](ADMIN_DEPLOYMENT_2026_10_19.md) · [Trainer Dev](TRAINER_DEPLOYMENT_2026_10_25.md).

**Último descanso de las series de carrera · 12/12/2026.** Javier pide que el
preparador pueda mandar una serie que pase al siguiente tramo al completar la
última repetición. «Omitir último descanso» queda a la vista en la edición de
la serie del deportista, ADMIN y Trainer. «Repetir grupo» conserva la opción
para una combinación de tramos. La omisión se guarda en la sesión y Garmin
la recibe en el bloque de repeticiones.
[Creador compartido](WORKOUT_EDITOR_SHARED_2026_10_22.md#creador-de-carrera-compacto--int-011).

**Destino de los avisos del preparador · 12/12/2026.** Javier pide que al tocar
un mensaje se abra su chat. Para una pauta con un único programa se abre la
ficha del programa. Una sesión suelta abre su fecha en la agenda. Los avisos
de mensaje sin destino resuelto abren Avisos filtrados por Mensajes y las
tandas de planificación sin destino único abren la agenda.
[Recorrido](TRAINER_PUSH_NOTIFICATIONS_2026_10_24.md).

**Rótulo de la preparación del Reloj · 12/12/2026.** Javier prueba la cuenta
previa y pide que Temporizador e Intervalos usen el mismo nombre. Ambos
muestran «Preparación · 3 s».
[Reloj](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#reloj--04112026).

**Globo de avisos y lectura en el chat · 12/12/2026.** Javier pide que los
avisos pendientes aparezcan en el icono del móvil y que abrir una conversación
marque los mensajes que se muestran. La lectura se limita a esa conversación
y a los mensajes recibidos en la página.
[Comportamiento por plataforma](TRAINER_PUSH_NOTIFICATIONS_2026_10_24.md).

**Push de EntrenaOP Dev en TestFlight interno · 12/12/2026.** Javier habilita
Push Notifications para el identificador de EntrenaOP y autoriza conectar a
Firebase Dev una clave APNs limitada a ese identificador y a distribución.
Firebase acepta la clave. La primera beta de push se prepara como
`1.43.0+92`, junto con el contador por conversación y la cuenta atrás de
Intervalos. La recepción física se verifica en el iPhone de ensayo.
[Distribución iOS](IOS_DEVELOPMENT.md#push-en-testflight-interno).

**Cuenta atrás en Reloj → Intervalos · 12/12/2026.** Javier pide tiempo para
colocarse antes de la primera ronda. El botón activa tres segundos de
preparación al iniciar o repetir una tanda y usa los avisos del temporizador.
[Recorrido](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#reloj--04112026).

**Mensajes pendientes en Preparador · 12/12/2026.** Javier pide que la tarjeta
de conversación del alumno indique si su preparador le ha escrito. El
contador corresponde a los avisos de mensaje pendientes de esa conversación
y usa la lectura explícita de Avisos.
[Recorrido](TRAINER_STUDENT_NOTICES.md#recorrido-y-límites).

**TestFlight para probadores externos · 11/12/2026.** Javier pide una
compilación Dev para personas que probarán EntrenaOP con invitación por correo.
La primera compilación externa se tramita mediante la revisión beta de Apple.
[Distribución iOS](IOS_DEVELOPMENT.md#testflight-externo-por-invitación).

**Salud en TestFlight interno · 11/12/2026.** Javier confirma corregir la
descripción de privacidad que Apple exige en `Runner.app` y preparar la beta
Dev `1.39.2+87` para el grupo interno. Las solicitudes de HealthKit son de solo
lectura. [Distribución iOS](IOS_DEVELOPMENT.md#testflight-interno-y-salud).

**Velocidad en la calculadora de ritmos · 11/12/2026.** Javier pide añadir
la equivalencia en km/h junto al resumen del resultado de la calculadora de
ritmos. Confirma la posición bajo el tiempo de la serie y el verde del
indicador de mínimos del TGCF. Pide corregir el corte de «Acumulado».
[Diseño](VISUAL_DESIGN.md#velocidad-en-el-resultado-de-la-calculadora-de-ritmos).

**Velocidad en cinta junto al ritmo · 09/12/2026.** Javier confirma mostrar
la equivalencia en km/h con un decimal junto al ritmo objetivo de los tramos
de carrera, también si se prescribe un rango, y debajo del tiempo de los
2.000 m en la calculadora TGCF.
[Series](RUNNING_STEPS_V2.md#velocidad-junto-al-ritmo)
· [Calculadora TGCF](PHYSICAL_ASSESSMENT_DOMAIN.md#ritmo-y-velocidad-de-los-2000-m).

**Web de lanzamiento para revisión privada · 01/12/2026.** Javier confirma
la portada, Calculadora TGCF y Entrenadores para la primera publicación. Pide
retirar los precios provisionales y la contratación de prueba, conservar el
registro y el acceso al portal Trainer y revisar la web en privado.
[Alcance](WEBSITE.md#primera-web-de-lanzamiento).

**Calculadora TGCF en la web · 30/11/2026.** Javier pide una pestaña
para calcular online y retomar la conexión de la portada con entrenadores.
La maqueta enlaza Deportistas, Entrenadores y Calculadora TGCF. La calculadora
usa el baremo 2027 de referencia y calcula en el navegador sin cuenta ni
historial. Javier pide presentarla por su nombre y retirar el reclamo de
gratuidad de la portada y de la calculadora.
[Alcance](WEBSITE.md#calculadora-tgcf-en-la-web).

**Nota orientativa sobre 10 en TGCF · 30/11/2026.** Javier aprueba mostrar
la nota junto al total cuando todas las pruebas exigibles tienen puntuación.
Se conserva el criterio de aptitud y el selector A–D de Aire y Espacio.
[Cálculo y presentación](PHYSICAL_ASSESSMENT_DOMAIN.md#nota-orientativa-sobre-10).

**Objetivos A–D de Aire y Espacio en TGCF · 30/11/2026.** Javier aprueba
añadir los cuatro objetivos del anexo E de la IG 60-28 debajo de Mínimos y
Máximos. El selector rellena marcas según edad y sexo con el baremo común.
[Regla de cálculo](PHYSICAL_ASSESSMENT_DOMAIN.md#objetivos-a-d-de-aire-y-espacio).

**Calentamientos reutilizables · 26/11/2026.** Javier confirma el selector de
calentamiento en el editor compartido de sesiones sueltas y de programa, con
la opción de omitirlo activada al elegirlo. Trainer puede crear sus propios
calentamientos y distinguirlos de EntrenaOP en el selector. Javier pide un
acceso directo a **Calentamientos** en **Biblioteca**, con **Crear calentamiento**
en la pantalla de entrada. El orden de Biblioteca es Ejercicios,
Calentamientos, Sesiones y Programas. El deportista puede
seguir el guiado o pasar a la parte principal con **Omitir calentamiento**
cuando el preparador lo permite. Javier retira la segunda acción para omitirlo.
[Trainer](TRAINER_PRIVATE_PROGRAMS.md#calentamientos-reutilizables)
· [ADMIN](PROGRAMAS_GUIADOS.md#calentamientos-reutilizables).

**Verificar la versión móvil por plataforma · 25/11/2026.** Javier pide que
la regla de versionado se aplique en todos los chats. El cambio funcional
incluye el incremento de versión y compilación en `pubspec.yaml`. Si la entrega
incluye instalación, se contrasta el paquete del dispositivo en Android y en
iOS por separado y se informa de cualquier instalación pendiente.
[Procedimiento](APP_BUILD_IDENTITY.md#verificar-una-actualización-en-el-móvil).

**Registro rápido en la serie · 25/11/2026.** Javier aprueba mostrar todas
las series juntas al desplegar el ejercicio. La actual se destaca, los datos
se editan en su fila y las futuras quedan como «Por realizar». Javier
confirma que, en series simples terminadas, un resultado válido escrito o
medido se guarde sin otro toque. Los objetivos sugeridos quedan pendientes
hasta que se revisen expresamente. Una sujeción por tiempo
puede registrar carga y el RPE previsto por su pauta.
Javier pide casillas más estrechas y resultados alineados en todas las filas.
Los recuadros grises aparecen también en el Samsung con la beta de Play.
Android usa desde `1.34.4+79` las mismas casillas de edición al tocar que iOS.
[Recorrido](SESSION_CONTROLS_2026_10_08.md#registro-en-la-fila-de-la-serie).

**Repetir visible desde el resultado · 25/11/2026.** Javier pide que
«Repetir entrenamiento» quede fijo abajo en la pantalla del resultado, como
«Empezar sesión» en la vista previa. La acción permanece visible durante la
consulta y ofrece continuar cuando ya hay una repetición abierta.
[Contrato](SESSION_CONTROLS_2026_10_08.md#repetir-una-sesión-pautada).

**Cerrar el entreno con registros pendientes · 25/11/2026.** Javier confirma
que las sesiones normales, incluidas las de programas por fases, se pueden
finalizar con un registro parcial. Los borradores se conservan en el dispositivo
y se pueden completar desde el historial. Las sesiones de preparación conservan
los datos requeridos por el algoritmo y las fases se avanzan manualmente.
Durante el entrenamiento, el cierre parcial se ofrece en el diálogo de salida.
[Contrato](SESSION_CONTROLS_2026_10_08.md#cierre-con-registros-pendientes).

**Ajustar el descanso en curso · 25/11/2026.** Los descansos que se pueden
saltar admiten ajustes de diez segundos. «Saltar descanso» sigue disponible
durante toda la cuenta atrás. Los temporizadores de trabajo, incluidos los
isométricos, terminan al alcanzar el tiempo pautado.
[Contrato](SESSION_CONTROLS_2026_10_08.md#ajustes-del-descanso-en-curso).

**Entreno de fuerza visible en el móvil · 25/11/2026.** Javier aprueba el
control para mantener la pantalla encendida durante la sesión y la vista de
la serie y el descanso en el bloqueo de iOS y Android. El ejecutor conserva
una sola fecha de fin de descanso para la app y la vista nativa.
[Contrato](SESSION_CONTROLS_2026_10_08.md#fuerza-en-la-pantalla-bloqueada).

**RH4.1 compacta en Trainer · 24/11/2026.** Javier pide reunir la rutina en
un programa que pueda pautarse desde «Para mí» y retirar los anexos sueltos.
Se conserva un ciclo A/B de seis días por semana, con variantes de lunes y
viernes. Las alternativas y los extras se explican como indicaciones.
[Aplicación](TRAINER_PRIVATE_PROGRAMS.md#organización-de-rh41-en-trainer).

**Duplicados de ejercicios en Trainer · 24/11/2026.** Javier confirma reutilizar
la ficha oficial cuando el movimiento es equivalente y retirar la copia privada
a la papelera. Una misma sesión privada puede combinar las dos bibliotecas. Al
sustituir una ficha se conserva la prescripción de la serie y sus indicaciones.
[Criterio](TRAINER_PRIVATE_EXERCISES.md#reutilizar-ejercicios-del-catálogo-oficial).

**Medición habitual por metros en ejercicios · 24/11/2026.** La ficha de un
ejercicio permite seleccionar metros en ADMIN, Trainer y la app. La medida
se propone al añadir el ejercicio a una posición nueva de una sesión.
[Contrato](TRAINER_PRIVATE_EXERCISES.md#medición-habitual-por-metros).

**Especialidades del directorio · 23/11/2026.** Javier aprueba un catálogo
común con selección múltiple en Trainer y filtro en la app del deportista.
Los entrenadores pueden sugerir nuevas especialidades y ADMIN resuelve las
peticiones desde Pendientes. [Contrato](TRAINER_PLATFORM.md#especialidades-del-directorio).

**Repetir una sesión pautada · 23/11/2026.** Javier aprueba que una pauta
completada o abandonada de Mi semana pueda repetirse con su prescripción
guardada. La repetición abre otro intento y conserva el anterior en el
historial. El resultado de la cita cambia cuando se completa el nuevo registro.
[Contrato](SESSION_CONTROLS_2026_10_08.md#repetir-una-sesión-pautada).

**Repetir desde el resultado · 23/11/2026.** Javier confirma el acceso al
final del detalle del resultado vigente de una pauta. La tarjeta de Inicio
abre el resultado y desde ahí se puede repetir o continuar el intento.
[Contrato](SESSION_CONTROLS_2026_10_08.md#repetir-una-sesión-pautada).

**Rodaje pautado con el móvil · 22/11/2026.** Javier pide grabar un
rodaje de Mi semana en Android e iOS con la pantalla bloqueada y detener el
GPS al pausar o terminar. Confirma que la ficha debe ofrecer el registro
manual existente junto a la grabación con el móvil. El 23/11 pide dar más
visibilidad a la grabación dentro del rodaje.
[Contrato](SESSION_CONTROLS_2026_10_08.md#rodaje-pautado-con-el-móvil).

**Carrera guiada con el móvil · 23/11/2026.** Javier pide ampliar el móvil a
series, intervalos y todas las modalidades de carrera que admite la pauta.
Confirma avisos al terminar cada trabajo y recuperación, vuelta manual y
registro completamente manual disponible. Aprueba un solo guiado con avance
automático o vuelta manual para pista. Autoriza la voz opcional por parciales
y pide que el ritmo sea visible desde la pantalla bloqueada. Implementado en
la versión 1.30.0, con aceptación física en ambos sistemas pendiente.
Javier pide que el ritmo se lea de un vistazo. La versión 1.30.1 destaca el
ritmo reciente dentro de la app y en la presentación nativa durante la carrera.
[Diseño y verificación](SESSION_CONTROLS_2026_10_08.md#carrera-guiada-con-el-móvil).

**Nombre editable de las preparaciones en ADMIN · 20/11/2026.** Javier pide
editar el título de la preparación desde su ficha en ADMIN. Se guarda sobre la
misma preparación y el nombre del catálogo sigue en el editor del baremo.
[Alcance](PHYSICAL_ASSESSMENT_DOMAIN.md#editar-el-nombre-de-una-preparación).

**Moderación directa de fichas en ADMIN · 20/11/2026.** Javier aprueba que el
responsable de cuentas pueda suspender o restablecer una ficha del directorio
desde Cuentas y Pro, aunque nadie la haya denunciado. Cada cambio guarda un
motivo y afecta solo a la ficha. La baja definitiva sigue fuera de este alcance.
[Contrato](TRAINER_PLATFORM.md#moderación-directa-de-fichas-en-admin).

**Primera beta interna en Google Play · 20/11/2026.** Javier encarga preparar
la distribución privada por enlace. Se mantiene la firma de distribución de
Google Play y se acepta que la APK previa requiere instalación limpia para
cambiar a Play. Compilación 57 publicada en el canal interno de Dev y enlace
habilitado. Pendientes la lista de testers y la aceptación en un Android.
[Estado y condiciones](STORE_LAUNCH.md#primera-prueba-interna-de-google-play--20112026).

**Borrado individual en Historial TGCF · 20/11/2026.** Javier aprueba que
el deportista pueda eliminar un test propio independiente desde su ficha,
con confirmación que muestra la fecha. Los tests asociados a Mejora FAS
conservan su recorrido y quedan protegidos también en el servidor.
[Contrato](PHYSICAL_ASSESSMENT_DOMAIN.md#borrado-individual-en-historial-tgcf).

**Puntuación literal del TGCF · 19/11/2026.** Javier confirma que manda la
fila exacta del BOE y que un intervalo contradictorio queda indeterminado.
Los objetivos de Mínimos y Máximos se comprueban con esa misma regla. App y
servidor la aplican a los nuevos resultados y preservan el cálculo guardado
en el historial. [Criterio y límites](PHYSICAL_ASSESSMENT_DOMAIN.md#puntuación-literal-del-tgcf).

**Nombre visible de la calculadora TGCF · 19/11/2026.** Javier confirma
«Calculadora TGCF» en Inicio, Herramientas, Marcas y la propia pantalla.
Herramientas muestra «Baremo 2027» debajo. Los registros personales se
identifican como tests TGCF y el programa conserva el nombre «Mejora FAS».
[Alcance](PHYSICAL_ASSESSMENT_DOMAIN.md#nombre-visible-de-la-calculadora-tgcf).

**Guía de uso en Trainer y ADMIN · 16/11/2026.** Los dos paneles ofrecen una
guía breve con accesos directos a sus pantallas. Está disponible en el lateral
y en Mi cuenta. Se puede posponer u ocultar por cuenta y panel en el navegador.
El recorrido ampliado agrupa las tareas por tema y muestra el paso activo en
la pantalla correspondiente. El índice permite consultar cualquier tarea.
Cuando un paso tiene un control fijo, se señala ese botón en su pantalla.
En Copiar semana la guía sigue dentro de la ventana hasta la revisión.
[Diseño](VISUAL_DESIGN.md#guía-de-uso-de-trainer-y-admin).

**Portadas 4:3 en los catálogos de ejercicios · 13/11/2026.**
ADMIN y Trainer muestran las fotos completas en un marco adaptable de hasta
128 × 96 píxeles lógicos, con las acciones en la esquina superior derecha.
La vista previa del editor de ambos portales muestra el mismo encuadre antes
de guardar.
[Diseño](VISUAL_DESIGN.md#miniaturas-43-en-los-catálogos-de-ejercicios-de-admin-y-trainer).

**Colecciones de ejercicios · 13/11/2026.** ADMIN y Trainer usan «Colecciones»
en la biblioteca y el creador de sesiones. La carpeta de cada ejercicio abre
un diálogo para marcar varias colecciones privadas o crear una. La selección
en lote añade ejercicios a una colección y conserva sus demás pertenencias.
El menú de cada colección permite renombrarla o eliminar su agrupación en
todos los ejercicios accesibles del contexto actual.
[Contrato](TRAINER_PRIVATE_EXERCISES.md#colecciones-de-ejercicios-en-lote).

**Ficha de ejercicios oficiales y filtros compartidos · 12/11/2026.**
Al iniciar una sesión, se fijan el texto, la foto y el vídeo de los ejercicios
oficiales con el mismo contrato que los privados. ADMIN y Trainer usan los
mismos filtros de músculo y material sobre sus respectivos catálogos.
[Contrato](TRAINER_PRIVATE_EXERCISES.md#ejercicios-oficiales-y-filtros-compartidos).

**Ficha de ejercicios privados en Trainer · 12/11/2026.** Javier confirma
que el texto, la foto y el vídeo actualizados deben verse en las sesiones
pendientes que utilizan el ejercicio, sin volver a pautarlas. La ejecución
fija esos tres campos al iniciarse. Los cambios de nombre, tipo, músculos,
material o dificultad conservan el versionado.
[Contrato](TRAINER_PRIVATE_EXERCISES.md#ficha-actualizada-y-conservación-al-iniciar).

**Una sesión abierta por cuenta · 12/11/2026.** Javier confirma que Inicio
debe ofrecer continuar una ejecución abierta aunque sea de ayer o se haya
iniciado fuera de agenda. Si la tarjeta del día ya ofrece retomar esa misma
ejecución, basta con ese acceso. Para empezar otra, puede retomar la anterior o
confirmar su descarte. Sigue vigente la caducidad de 24 horas sin actividad.
[Contrato del ejecutor](SESSION_CONTROLS_2026_10_08.md#una-sesión-abierta-por-cuenta--12112026).

**Actualizar pautas de programas · 12/11/2026.** Javier confirma la selección
de uno, varios o todos los alumnos, con vista previa de sesiones y una sola
confirmación. Se aplican revisiones a citas pendientes con correspondencia
inequívoca. Las iniciadas y las adaptadas individualmente quedan protegidas.
[Recorrido](TRAINER_PRIVATE_PROGRAMS.md#actualizar-pautas-de-programas--12112026).

**Color y programas pautados · 12/11/2026.** Javier confirma elegir el color
del alumno desde su ficha, con opción Automático, y ver los programas pautados
en Preparador con fases y progreso. El calendario y el programa comparten la
misma cita y su estado. [Recorrido](TRAINER_PRIVATE_PROGRAMS.md#color-y-programas-pautados--12112026).

**Tarjetas de los portales · 12/11/2026.** Javier pide que las tarjetas de
un mismo listado tengan la misma altura aunque unos títulos ocupen una línea
y otros dos, con el contenido centrado en vertical. Se aplica a los catálogos
de Trainer y ADMIN.
[Criterio visual](VISUAL_DESIGN.md#tarjetas-de-listado--12112026).

**Filtros de Ejercicios en Trainer · 12/11/2026.** Javier pide localizar
ejercicios rápidamente y agrupar nombres musculares equivalentes. «Mis
ejercicios» y «EntrenaOP» combinan búsqueda, músculo, material y colecciones.
Los alias se unifican al consultar el catálogo, conservando las versiones
guardadas. [Criterio y alcance](TRAINER_PRIVATE_EXERCISES.md#filtros-rápidos-y-nombres-musculares--12112026).

**Carga real opcional en fuerza · 12/11/2026.** Javier confirma que el
deportista debe poder registrar los kilos empleados aunque la pauta solo
indique repeticiones y RIR. Los kilos reales pueden quedar en blanco incluso
si existe una carga objetivo. La app permite introducirlos en la sesión y
corregirlos en el historial. [Contrato del ejecutor](SESSION_CONTROLS_2026_10_08.md#carga-real-opcional-en-fuerza).

**Ejercicios EntrenaOP en Biblioteca · 11/11/2026.** Javier pide que la
tarjeta oficial use el mismo acento naranja que Sesiones EntrenaOP para
distinguirla de Mis ejercicios. [Criterio visual](VISUAL_DESIGN.md#semanas-por-gesto-y-biblioteca-ajustada--ui-043--16102026).

**Marcas objetivo FAS · 11/11/2026.** Javier confirma los controles
«Mínimos» y «Máximos» debajo de H/M, con selección exclusiva u opcional.
Recalculan las marcas al cambiar edad o categoría. Editar una marca o
volver a pulsar el control activo desactiva el modo y conserva los valores.
Se mantiene la estética y el guardado explícito.
[Criterio](PHYSICAL_ASSESSMENT_DOMAIN.md#marcas-objetivo-en-la-calculadora-fas).

**Caducidad de sesiones en curso · 10/11/2026.** Javier confirma que un
entrenamiento que se dejó abierto durante días debe descartarse por completo.
Desaparece con sus resultados y no cuenta en el historial ni en el progreso.
Se fija un plazo de 24 horas desde la última actividad registrada en el
servidor, con descarte automático y sin afectar sesiones ya cerradas.
[Contrato del ejecutor](SESSION_CONTROLS_2026_10_08.md#caducidad-de-sesiones-en-curso--10112026).

**INT-012/INT-023 · Revisar variantes de recepción y esfuerzo · 06/11/2026.**
Javier pide revisar los conectores implementados y los casos de series,
repeticiones y recuperaciones para evitar recepciones detenidas antes del
historial. Indica que cree haber registrado RPE y zapatillas; no confirma el
valor concreto ni su llegada al servidor. Se conserva la evidencia original,
se utiliza el esfuerzo declarado compatible con el historial y se mantiene
revisión cuando falta identidad suficiente. No se transforma el supuesto 4 en
un resultado ni se anuncia importación de material sin un contrato acreditado.
[Matriz, correcciones y límites](audits/DEVICE_RETURN_MATRIX_2026_11_06.md).

**Dominadas · salida de australianas automáticas · 05/11/2026.** Javier
señala que el laboratorio sigue añadiendo remo a perfiles de 25 estrictas.
Acuerda retirarlo al calcular con una referencia de cinco dominadas estrictas
o más. El corte es un criterio de diseño del ensayo, pendiente de validación
observada. Propone estudiar potencia, lastre e isometrías para perfiles de
15–25, con las sesiones y pausas aún por concretar. La retirada no activa
esas variantes. [Reproducción y corrección](ESTRATEGIA_DOMINADAS_PROPUESTA.md#salida-de-australianas-automáticas--05112026).

**Estado independiente de desplegables · 05/11/2026.** Javier pide revisar y corregir la colisión de estado detectada en FAS/Tropa también en ADMIN, Trainer, los creadores compartidos y el deportista. Se conserva el diseño: plegado y desplazamiento de cada control tienen identidades distintas; restaurar un apartado no puede ejecutar setState durante build. [Alcance y comprobación](audits/EXPANSION_STORAGE_2026_11_05.md).

**Google Play · cuenta personal creada · 05/11/2026.** Javier completa y paga
el alta personal. La consola confirma la cuenta, con verificaciones pendientes
de identidad, operador, dispositivo Android y teléfono; Crear aplicación aún
está deshabilitado. Solicita conocer el circuito de subida, sin declarar cerrado
el núcleo deportivo ni activar distribución o ventas. El alta posterior actualiza
el límite inicial de no registrar cuentas de pago de esta preparación.
[Estado y siguiente paso](STORE_LAUNCH.md#alta-personal-realizada--05112026).

**Tiendas · preparar sin desplegar · 05/11/2026.** Javier aclara que no quiere
subir la app todavía: quiere preparar la salida para cuando estén cerrados
sesiones, programas y preparaciones. Google Play es la primera opción preferida.
Se mantiene la distribución privada actual; no se dan de alta cuentas de pago
ni se envían binarios ni se activa producción o cobros por esta preparación.
La lista de cierre distingue núcleo deportivo, aceptación física y requisitos
de lanzamiento, sin convertir las ampliaciones futuras en bloqueos automáticos.
[Preparación y límites](STORE_LAUNCH.md).

**Edad libre en la calculadora FAS · 05/11/2026.** Javier confirma conservar
el diseño actual y permitir simular otra edad con entrada manual o deslizador,
sin modificar el perfil ni registrar automáticamente. La edad del perfil solo
propone el valor inicial. El 19/11/2026 Javier confirma que se debe usar la
fecha guardada al abrir la calculadora y conservar el selector libre. Al
guardar se vuelve a comprobar la edad propia en la fecha del test. Una
diferencia requiere recalcular, revisar y volver a confirmar el guardado.
Se conserva la lectura y escritura de la revisión de
baremo publicada. [Recorrido](PHYSICAL_ASSESSMENT_DOMAIN.md#edad-libre-en-la-calculadora-fas).

**Retención de compilados Trainer · 05/11/2026.** Para desbloquear la copia cifrada de Dev, Javier autoriza la limpieza de los 106 ZIP antiguos del plan revisado y automatizar la misma regla de cinco recientes más la versión publicada. Se conserva el límite de almacenamiento; la autorización afecta a compilados Trainer, sin ampliar la eliminación a otros recursos. [Alcance y evidencia](audits/TRAINER_COMPILED_RETENTION_2026_11_05.md).

**Autoría versionada de FAS/Tropa · 05/11/2026.** Javier aprueba implementar la propuesta con revisión, publicación e historial protegido. Primer bloque: presentación, fuente, vigencia y valores de baremos, con lectura/cálculo/guardado coherentes por versión en ADMIN, app y servidor. Las preparaciones existentes conservan su revisión; los nuevos resultados FAS guardan el cálculo de servidor sin reinterpretar los anteriores. Identidades, unidades, protocolos y estructura quedan protegidos; editar condiciones de entrenamiento será el siguiente bloque. [Contrato y alcance](BUILTIN_ASSESSMENT_AUTHORING.md).

**Repetir la pestaña activa para volver arriba · 05/11/2026.** Javier solicita
volver al principio de la pantalla al tocar de nuevo su destino inferior.
La acción desplaza la vista vertical abierta en la sección. El cambio entre
secciones recupera su posición anterior.
Javier precisa que también debe funcionar en las cuatro secciones del
espacio profesional del preparador.
[Recorrido de Pulso](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#barra-pulso-del-deportista--04112026).

**Consulta de FAS/Tropa y revisión de creadores · 05/11/2026.** Javier señala fichas que parecen vacías y pide revisar creadores. Se confirma que los dos planes usan catálogos integrados distintos del creador configurable. ADMIN incorpora consulta de sus datos existentes y elimina mensajes/acciones equivocados, sin alterar su autoría ni sus versiones. Hacerlos editables requiere acordar una autoría versionada completa; la conversión sigue siendo propuesta. [Diagnóstico y alcance](audits/ADMIN_CREATORS_PREPARATIONS_2026_11_05.md).

**Revisión visual de ADMIN · 05/11/2026.** Javier pide revisar con varios agentes los colapsos de laboratorio y la eficiencia de ADMIN, y aclara que son solapamientos. Se corrigen fallos reproducidos conservando diseño y reglas deportivas; paginación y otros cambios importantes se presentan como propuesta antes de aplicarse. [Alcance y resultados](audits/ADMIN_REVIEW_2026_11_05.md).

**Comparación de australianas en laboratorio · 05/11/2026.** Javier pide
comparar su circuito supino con la progresión de referencia a 26 y 52 semanas,
con niveles y material distintos, y revisar sesiones, adaptación y evidencia
antes de activarlo. El circuito conserva datos propios por ancho y segundos
de hold. Se ensaya como apoyo final cuando existe material y tiempo, y como
principal cuando solo hay barra baja. El uso en preparaciones requiere validar
su integración con registros y publicación en servidor.
[Comparación y uso desde Admin](ESTRATEGIA_DOMINADAS_PROPUESTA.md#comparación-de-australianas--05112026).

**Pulso en la navegación del deportista · 04/11/2026.** Javier elige Pulso
para móvil y confirma «Entrena» en el centro con la silueta del OP del
logotipo original. La selección abre la rama de entrenamiento existente.
Javier pide que se vea el contenido alrededor de la barra. Las cinco
portadas desplazan su contenido detrás de Pulso y el botón pierde su reborde.
[Diseño y alcance](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#barra-pulso-del-deportista--04112026).

**Dominadas de 0 a 25 · ensayo de laboratorio · 04/11/2026.** Javier pide
ensayar la progresión a 26 y 52 semanas con diferentes niveles, materiales
y agendas de carrera antes de plantear su activación. El laboratorio de Admin
permite revisar las semanas y sus decisiones con resultados ficticios.
[Reglas, ejemplos y límites](ESTRATEGIA_DOMINADAS_PROPUESTA.md#primer-ensayo-en-el-laboratorio-de-admin).
Javier aclara que los cambios de anchura y el hold de su circuito son de
australiana supina. La receta queda como [hipótesis de laboratorio](ESTRATEGIA_DOMINADAS_PROPUESTA.md#variante-candidata-con-dos-sesiones-de-calistenia).

**Objetivo personal en una preparación oficial · 04/11/2026.** Javier ve
bien partir de un objetivo personal activo por preparación. El trabajo de
las pruebas tiene prioridad sobre ese extra. La prioridad debe aplicarse
tanto al construir la semana como al ordenar una sesión. Javier pide aplicar
el límite y comprobar la publicación de FAS con y sin farmer carry. La regla
y su comprobación quedan en el
[contrato de objetivos personales](PROGRAMA_ADAPTATIVO.md#objetivos-personales-en-preparaciones-oficiales).

**Control de plancha y práctica de agilidad · 04/11/2026.** Javier confirma
que si un control de plancha quitaría toda la práctica esencial de agilidad
de esa semana, se busca otro día y se aplaza cuando no hay uno compatible.
La práctica protegida puede ser técnica, por sectores o del circuito completo.
[Regla y ensayo](CONTROLES_ADAPTATIVOS.md#coste-y-colocación).

**Cobertura y evidencia de la semana adaptativa · 04/11/2026.** Javier pide
corregir los fallos reproducidos en carrera, rendimiento y coordinación. La
colocación del 2 km conserva la práctica de las pruebas obligatorias y la
decisión declara las exposiciones que se publican. Carrera distingue días
adversos, omisiones confirmadas y marcas del mismo día. La progresión de
agilidad y los controles de flexiones se apoyan en trabajo acreditado.
[Verificación](audits/AUDITORIA_ADAPTATIVA_2026_11_04.md#corrección-de-los-hallazgos).

**Control posterior a la mejora de las series · 04/11/2026.** Javier autoriza
corregir el cambio de pauta por falta de transferencia. La tendencia de 2 km
solo justifica ese cambio si su último control comparable es de un día posterior
a la última serie usada para detectar la mejora. La referencia sigue disponible
para calcular ritmos. [Prueba](MOTOR_CARRERA_2K_V6.md#orden-del-entrenamiento-y-del-control-de-2-km).

**Estancamiento y decisiones de entrenamiento · 04/11/2026.** Javier descarta
el aviso «el mismo trabajo te cuesta menos» y prioriza mejorar la prescripción
y el rendimiento. El ensayo de esfuerzo queda como antecedente. La revisión
se centra en qué evidencia justifica cambiar la próxima sesión y en cuándo
hay una marca comparable para evaluar ese cambio.
[Diagnóstico](MOTOR_CARRERA_2K_V6.md#orden-del-entrenamiento-y-del-control-de-2-km).

**Reloj en Herramientas · 04/11/2026.** Javier confirma una pantalla de
cronómetro, temporizador rápido e intervalos. Trabajo, descanso y rondas se
ajustan antes de iniciar. Basta con mantener la pantalla encendida durante la
cuenta en el móvil. El reloj funciona localmente, sin ejercicios ni resultados.
[Recorrido](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#reloj--04112026).

**Vueltas, mitad de tiempo y Reloj horizontal · 04/11/2026.** Javier pide
milésimas y vueltas en el cronómetro, aprovechar los avisos de mitad de tiempo
y poder ver el reloj con el iPhone 12 apoyado en horizontal.
[Recorrido](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#reloj--04112026).

**Presentación de vueltas y tiempo manual · 04/11/2026.** Tras probar Reloj
en iPhone, Javier pide aprovechar el espacio para ver las vueltas, mostrar
dos decimales y usar el formato de reloj de la app para la entrada manual.
[Recorrido](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#reloj--04112026).

**Controles del Reloj · 04/11/2026.** Javier pide separar Pausar, Vuelta y
Reiniciar y darles una presentación propia dentro de Reloj.
[Recorrido](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#reloj--04112026).

**Preparación opcional del temporizador · 04/11/2026.** Javier pide poder
activar una cuenta previa para colocarse antes de empezar. Reloj usa tres
segundos y los avisos existentes de preparación e inicio. Javier pide también
cuidar el aspecto general de la pantalla. El tiempo y la fase se agrupan y
los parciales se distinguen con separadores.
[Recorrido](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#reloj--04112026).

**Pulso y cierre de la preparación desde el reloj · 04/11/2026.**
Javier confirma conservar la frecuencia cardíaca para consulta y excluirla de
las decisiones del plan. El análisis de rodajes mostró que el modelo de reloj
no acredita que se usara el mismo sensor. Javier pide que Garmin y Apple Watch
puedan cerrar las sesiones de preparación como las pautas del preparador.
El cierre y la valoración deportiva se comprueban por separado. Se retoma el
estancamiento con ritmo, esfuerzo declarado, dosis y marca comparable.
[Carrera](MOTOR_CARRERA_2K_V6.md#pulso-y-cierre-desde-el-reloj)
· [Garmin](DEVICE_GARMIN_ACTIVITY_RETURN.md)
· [Apple Watch](DEVICE_APPLE_WATCH.md).

**PLAN-032 · Desviaciones leves de ritmo · 04/11/2026.**
Javier confirma que un parcial ligeramente fuera del objetivo debe seguir
contando si el resto de la ejecución es compatible. Con una pauta de
3:40–3:50/km, 3:38 y 3:53 pueden acreditar trabajo tolerado. La app orienta
el ajuste y v6 interpreta la desaceleración junto al margen del último tramo.
[Contrato y regresión](MOTOR_CARRERA_2K_V6.md#desviaciones-leves-de-ritmo--plan-032).

**PLAN-031 · Registro manual del 4×2 sin distancia · 04/11/2026.**
Javier autoriza que los metros sean opcionales en los intervalos aeróbicos
de entrada de carrera v6. La duración y las pausas reales se guardan junto
con el esfuerzo que declare el deportista. El motor distingue tolerancia
por tiempo, trabajo parcial y dificultad. La progresión por ritmo conserva
su requisito de parciales medidos.
[Contrato y prueba](MOTOR_CARRERA_2K_V6.md#registro-manual-del-42-por-tiempo--plan-031).

**PLAN-030 · Alternativa de agenda para la carrera · 04/11/2026.**
Javier confirma mostrar qué sesión propia de fuerza se puede mover y cómo
quedaría la semana. El coordinador vuelve a calcular con esa fecha hipotética.
El deportista puede conservar la propuesta o reprogramar desde su agenda.
[Contrato y prueba](PROGRAMA_ADAPTATIVO.md#alternativa-de-agenda-para-la-carrera--plan-030).

**PLAN-029 · Conservar la primera sesión de calidad · 04/11/2026.**
Javier autoriza corregir el bloqueo reproducido en la semana 39. Si, al
buscar una segunda sesión de calidad, el motor v6 intenta reconstruir la
primera con una receta que no cabe, descarta el reparto y conserva la
propuesta válida. El número de escalón no garantiza una duración menor.
[Contrato y prueba](MOTOR_CARRERA_2K_V6.md#primera-sesión-de-calidad--plan-029).

**PLAN-028 · Orden de la evidencia de carrera del mismo día · 04/11/2026.**
Javier autoriza corregir el empate que alteraba la semana publicada. El motor
v6 conserva el día local para sus ventanas y usa el instante observado para
ordenar las ejecuciones del mismo día. Si falta la hora o coincide, el
desempate usa la fecha programada y el contenido deportivo, independientemente
del UUID y del orden de recepción.
[Contrato y regresiones](MOTOR_CARRERA_2K_V6.md#orden-de-ejecuciones-del-mismo-día--plan-028).

**PLAN-027 · Días de práctica para el control de 2 km · 04/11/2026.** Javier
autoriza corregir el conteo del selector de controles. La práctica tolerada
se acredita por fecha local distinta de realización. Cuatro salidas del mismo
día acreditan un día y resultan insuficientes para proponer el control.
[Contrato y regresión](CONTROLES_ADAPTATIVOS.md#días-distintos-en-carrera--plan-027).

**INT-021 · 04/11/2026 · Nombres legibles en Fuerza nativa.** Javier señala
que los identificadores `EOP…` siguen apareciendo después de vincular su cuenta
habitual. La Beta 1.7 pide un título nativo de hasta 22 bytes ASCII, con una
abreviatura del título y un sufijo único por exportación. La lista de EntrenaOP
conserva el título completo. La apertura sigue exigiendo coincidencia exacta y
permiso vigente. La 1.6 conserva el formato anterior. [Detalle](DEVICE_GARMIN_TRAINING.md#nombres-legibles-en-fuerza--04112026).

**INT-021 · 04/11/2026 · Fuerza Connect IQ y notas largas.** La beta consulta
la cuenta vinculada al reloj, que en el incidente era la secundaria de pruebas.
La cita de la cuenta habitual estaba entregada por Training API. Para evitar
otro bloqueo de su FIT, el exportador conserva las indicaciones generales largas
en notas numeradas de los primeros pasos, con aviso previo y sin añadir pasos.
Se conserva el rechazo cuando falta espacio. El cambio está comprobado con el
FIT de la cita y desplegado en Dev. Queda la aceptación física tras vincular la
cuenta correcta. [Detalle](DEVICE_GARMIN_TRAINING.md#fuerza-en-connect-iq-y-notas-largas--04112026).

**STR-042 · Evidencia de rendimiento del mismo día · 04/11/2026.** Javier
autoriza reproducir el fallo por el flujo normal y corregir únicamente el
punto confirmado. Dos ejecuciones comparables del mismo día cuentan como un
solo día. Si una indica dificultad y otra tolerancia, se aplica la respuesta
ya prevista ante dificultad con independencia del orden de los cierres.
El estancamiento y las posibles mejoras del alta se revisarán aparte.
[Contrato y regresión](PROGRAMA_ADAPTATIVO.md#evidencia-de-rendimiento-del-mismo-día--str-042).

**UI-067 · Preparación coherente y configuración recuperable · 03/11/2026:**
Javier autoriza corregir los fallos reproducidos en la revisión de preparaciones,
conservando estética, procesos y reglas del algoritmo. Ficha y plan publicado
comparten contexto y semana sin crear un ciclo de páginas; configurar sigue
siendo una tarea distinta, sin utilizar una semana histórica como orden de
cálculo. El borrador recupera localmente su último paso por titular y objetivo,
supeditado a los datos guardados; esto no activa ni concede derechos. Se valida
junto al campo y se protege la salida de referencias sin guardar. Se mantiene
la prioridad de los estados activos y, a falta de ellos, una preparación pendiente
precede a una finalizada. Visitar otra preparación no elige un nuevo generador.
No cambian SQL, progresión, prescripción, continuación automática ni Pro.
[Implementación y límites](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#preparación-configuración-y-consulta--03112026).

**PRG-010 · Terminar sin registrar todo · 03/11/2026:** Javier confirma que el
deportista puede terminar una rutina repetible sin registrar todas sus series.
Se distingue haber terminado de entrenar de haber declarado resultados: cierre
completado con marca explícita de registro incompleto, datos confirmados intactos,
series restantes sin registrar y sin RPE inventado. Cubre también sesiones sueltas
oficiales y personales; no modifica pautas del preparador, preparaciones
adaptativas ni programas por fases. Comprobación de ámbito/propiedad en servidor,
recibos idempotentes y cola por cuenta. [Contrato y validación](PROGRAMAS_GUIADOS.md#terminar-sin-registrar-todo--prg-010--03112026).

La comprobación de PRG-010 detecta y corrige una regresión del inicio: las copias
editoriales `algorithm` estaban recibiendo la guarda adaptativa Pro. El programa
autorizado usa un contexto privado y transaccional; Free conserva su plaza de
programa y el inicio adaptativo sigue requiriendo Pro, incluso por plantilla
directa. No cambia el criterio comercial acordado.

**INT-023 · Tipos de fase y ritmo de recuperación · 03/11/2026:** Javier señala
que una recuperación Apple no debe presentarse como carrera con ritmo absurdo.
Garmin ya entrega intensidad e índice FIT; se conserva su correspondencia.
En Apple prevalece el mapa confirmado, incluidas vueltas agrupadas u orden
revisado. Sin él se muestra el tipo según la pauta solo por consenso de alineaciones
en orden, con cero o una omisión y tolerancia superior de dos segundos en fases
por tiempo. No se usa velocidad ni distancia pautada para decidir el tipo. Las
fases dudosas quedan sin identificar. Es una proyección de presentación: no
cambia medidas, mapa de series, cierre ni ejecución canónica. Descanso y
recuperación libre no muestran ritmo; una recuperación con objetivo de ritmo
sí puede mostrarlo, preservando el fartlek. La tarjeta es común al deportista,
Trainer y ADMIN. [Contrato y límites](DEVICE_APPLE_WATCH.md#tipos-de-fase-y-ritmo-pertinente--03112026).

**INT-023 · Cierre Apple con desglose parcial y grabaciones consultables · 03/11/2026:**
Javier pide resolver el bloqueo usando su carrera ya registrada. Una referencia
WorkoutKit exacta, validada para su titular, pauta vigente y ventana acordada,
puede acreditar la sesión aunque no permita asignar todos los intervalos a sus
series. El cierre conserva las medidas disponibles y deja las series sin
atribución; no las inventa como realizadas ni omitidas. Un recibo privado
habilita exclusivamente este cierre. Las grabaciones de cada dispositivo se
consultan por separado desde el resultado, también en Trainer y en el historial
del deportista. Una ejecución ya cerrada con Garmin no se sustituye por Apple.
[Contrato](DEVICE_APPLE_WATCH.md#resultado-parcial-y-grabaciones-por-dispositivo--03112026).

**INT-023 · Validar Apple con la carrera ya registrada · 03/11/2026:** Javier
recuerda que la carrera se grabó con ambos relojes y pide aprovechar esa evidencia.
Se comprueban recepción Apple y vínculo a la pauta. El desglose tiene fases y
distancias incompletas para el mapa automático actual; no se inventan datos ni
se crea otra ejecución de la cita ya completada con Garmin. La comprobación de
segundo plano queda separada: el observador ya existe en el código, pero recibir
la carrera no acredita el estado de ejecución del iPhone. Fuerza Apple no está
implementada ni se da por aceptada a partir de Garmin.
[Comprobación](DEVICE_APPLE_WATCH.md#comprobación-con-la-grabación-existente--03112026).

**TRN-033 · Resultados propios de pautas externas en Para mí · 03/11/2026:**
Javier muestra una pauta realizada de su preparador cuyo inspector solo ofrece
la receta. Se conecta «Ver resultados» con el lector deportivo ya existente,
cuando el calendario autorizado acredita resultado. Consultar como titular no
exige conceder consentimiento a terceros ni permite editar la pauta o revisar
como su autor. La excepción se limita a identidad esperada igual al titular;
sesión profesional MFA viva, aislamiento y lista positiva siguen vigentes.
Otros preparadores conservan vínculo y consentimiento cuando corresponda.
[Contrato](TRAINER_SELF_TRAINING.md#resultados-propios-de-pautas-externas--03112026).

**INT-012 · Registrar lo realizado aunque se recorten series · 03/11/2026:**
Javier confirma que una sesión identificada debe completarse con las mediciones
reales aunque el alumno termine series antes; el preparador necesita conocer
esa diferencia. Se separa identidad de paso y cumplimiento de distancia:
índices nativos continuos más tipo compatible permiten conservar la serie
recortada sin convertirla en la dosis pautada. Sin identidad suficiente,
conflictos de receta o vueltas sin correspondencia sigue la revisión. Se
mantienen pauta, mediciones originales y RPE pendiente; completar no equivale
a cumplir todos los objetivos. Este criterio amplía la decisión anterior de
recibido/vinculado sin completar para las discrepancias de dosis identificables.
[Contrato](DEVICE_GARMIN_ACTIVITY_RETURN.md#series-recortadas-con-identidad--03112026).

**INT-012 · Pauta identificada y revisión en la bandeja · 03/11/2026:** Javier
pregunta cómo asociar una carrera que Trainer presenta pendiente de asociar,
aunque el retorno ya tiene un vínculo inequívoco. La bandeja propia distingue
ese vínculo pendiente de revisión de una actividad sin pauta. Reutiliza la
coincidencia persistida por el trabajador, sin inferir por nombre/fecha ni cerrar
la sesión. Muestra la pauta identificada; una coincidencia ambigua conserva el
estado sin asociar. La revisión y confirmación siguen en la app del deportista.
[Contrato](DEVICE_GARMIN_ACTIVITY_RETURN.md#pauta-identificada-en-la-bandeja--03112026).

**INT-012/INT-023 · Lectura profesional común antes de completar · 03/11/2026:**
Javier señala la incoherencia de mostrar al preparador el retorno Apple mientras
el Garmin recibido quedaba limitado al titular. Ambos se proyectan por pauta
mediante el mismo lector y tarjetas compartidas, conservando origen, mediciones
y revisión. El preparador autor necesita acceso profesional, sesión MFA viva y
relación vigente; no se amplía a actividades sin vínculo ni a pautas de otros
preparadores. No se completa la cita por leer o recibir los datos. El contrato
añade `device_results`, mantiene el campo Apple anterior y evita duplicar datos.
Se conserva compatibilidad mientras se actualizan los clientes. Dos relojes en
las pruebas no equivalen a dos ejecuciones; el uso habitual admite una fuente.
[Contrato y comprobación](DEVICE_GARMIN_ACTIVITY_RETURN.md#lectura-profesional-antes-del-cierre--03112026).

**Series de carrera y alcance de fuerza · 03/11/2026:** Javier corrige la
terminología: una carrera de intervalos tiene series; en fuerza, cada serie
contiene repeticiones. Los nombres técnicos de repetición de un patrón en las
API no cambian esa terminología de producto. El contador de carrera del fēnix
está aceptado; fuerza mantiene envío como pasos individuales. La prueba previa
de banca acredita transporte y recuperación de series, repeticiones, cargas y
tiempos con actividad simulada, no un contador nativo de grupos de fuerza.
[Alcance](DEVICE_GARMIN_TRAINING.md#series-de-fuerza-y-contador--03112026).

**INT-012 · Conservar grabaciones Garmin sin desplazamiento · 03/11/2026:**
Javier aclara que la prueba del contador se realizó parado en la oficina. Connect
muestra distancia cero y el dominio la rechazaba por exigir una distancia
positiva. Cero medido se conserva como cero; no se sustituye por ausencia ni se
calcula ritmo. Se admite en la observación y los totales históricos, manteniendo
límites y permisos. El conciliador conserva el vínculo inequívoco, pero exige
revisión y no completa automáticamente una carrera sin desplazamiento. Corrección
desplegada y probada en Dev. La grabación rechazada se recupera desde el FIT
original exportado por Javier, validando integridad y receta y auditando la
recuperación administrativa. Se comprueba visible en la bandeja propia de
Trainer. No se fabrica evidencia ni se presenta esta recuperación manual como
un reenvío oficial o una nueva aceptación de recepción automática.
[Contrato](DEVICE_GARMIN_ACTIVITY_RETURN.md#grabaciones-sin-desplazamiento--03112026).

**INT-009/INT-012 · Aceptación física parcial Garmin · 03/11/2026:** Javier
localiza la prueba corta en el fēnix y confirma la vista «repetir ×3» y el avance
1/3, 2/3 y 3/3. La pauta anterior del preparador conserva su entrega plana,
anterior al cambio de exportador; no se atribuye al editor o a su autoría. Tras
guardar la prueba llega el aviso automático Garmin, pero el importador rechaza
el archivo con `invalid_activity` antes de persistir la observación. El contador
queda aceptado; el retorno completo y su consulta en Trainer siguen pendientes
del diagnóstico del FIT original. No se infiere la causa ni se inventan datos.
[Evidencia y límites](DEVICE_GARMIN_ACTIVITY_RETURN.md#prueba-del-contador-en-el-reloj--03112026).

**Pruebas iOS · mantener Xcode · 03/11/2026:** Javier descarta TestFlight para
este recorrido. Se mantiene instalación con Xcode y el iPhone conectado o
accesible por una conexión de desarrollo configurada; un Mac encendido a
distancia no acredita acceso al teléfono. Las aceptaciones Apple que requieren
una app nueva quedan pendientes hasta instalarla. [Guía](IOS_DEVELOPMENT.md).

**INT-012 · Recibido y vinculado antes de completar · 03/11/2026:** Javier
confirma avances manuales de los últimos intervalos y pide ver igualmente los
datos Garmin recibidos junto a Apple en su semana. La asociación inequívoca de
receta se conserva aunque los intervalos necesiten revisión; recibir/vincular
no acredita cumplir la dosis ni completa la pauta. La consulta propia devuelve
ambos proveedores con sus datos originales y estado independiente. Los bloques
FIT repetidos y los pasos planos comparten la misma referencia expandida.
[Contrato](DEVICE_GARMIN_ACTIVITY_RETURN.md#recibido-y-vinculado-sin-completar--03112026).

**Foto de Perfil · avisos acotados · 03/11/2026:** Javier informa de un aviso
repetido de cambio de foto en otras pantallas. Un fallo al leer la foto no debe
anunciar una subida fallida ni una selección pendiente inexistente. El control
oculto deja de recargarse al reanudar; la lectura fallida se indica localmente
y se reintenta desde el avatar. Los cambios reales mantienen confirmación,
identificador de subida y reintento. No cambian permisos o almacenamiento.

**INT-009/INT-023 · Repeticiones nativas en relojes · 03/11/2026:** Javier
detecta que en una pauta de series sucesivas no ve el contador de vuelta. Se
contrasta la receta enviada: sus diez trabajos y recuperaciones estaban
conservados, pero exportados como pasos sueltos. La traducción añade grupos
derivados de repeticiones idénticas dentro de cada elemento, sin cambiar editor,
persistencia, versión de pauta ni la secuencia expandida para resultados.
Garmin recibe `WorkoutRepeatStep`; Apple, bloques `IntervalBlock` con sus vueltas.
Solo se agrupan secuencias cuya expansión es idéntica, con ritmos, notas, medidas
y recuperación final conservados. El lector Apple admite la composición anterior
y la nueva, mediante comparación exacta. La indicación concreta del contador en
cada reloj requiere aceptación física. No se reenvía la carrera ya realizada.
[Contrato y límites](RUNNING_STEPS_V2.md#repeticiones-nativas-al-exportar--03112026).

**INT-023 · Agenda automática Apple desde el iPhone · 03/11/2026:** Javier
detecta que una carrera de hoy solo aparece al programarla manualmente; el vídeo
la muestra como candidata sin recibo previo. La programación anterior era manual,
independiente de la recogida automática de resultados. Se amplía el recorrido
con activación explícita por cuenta e instalación: conciliar nuevas carreras de
entrenador/algoritmo, revisiones, fechas y retiradas al abrir/volver a la app y
cada minuto en primer plano. Se comprueba el calendario local de WorkoutKit,
sin confundir el ACK del servidor con recepción física, ni reprogramar pautas
ya realizadas. Se mantienen contrato deportivo, derechos del servidor y permisos
de resultados separados. No promete entrega desde nube con el iPhone cerrado.
[Implementación y límites](DEVICE_APPLE_WATCH.md#agenda-automática-desde-el-iphone--03112026).

**Ubicación del preparador y búsqueda flexible · 02/11/2026:** Javier aclara
que provincia y localidad pertenecen a la ficha del entrenador. Provincia se
elige del catálogo español (50 provincias y Ceuta/Melilla), con isla opcional en
los archipiélagos y localidad libre opcional. Buscar admite provincia, isla o
localidad, palabras parciales en cualquier orden y texto sin tildes/mayúsculas;
no exige localidad para buscar por provincia. Se conservan fichas anteriores sin
inferir ubicaciones. En presencial basta provincia o la localidad ya admitida;
en online no se impone una ubicación. No cambian permisos ni publicación.
[Contrato y comprobación](TRAINER_DIRECTORY_LOCATIONS_2026_11_02.md).

**Regalar Trainer con ficha opcional en la app · 02/11/2026:** Javier confirma
que ADMIN debe elegir si el acceso regalado incluye publicar una ficha en el
directorio de la app. La elección es explícita y comparte la vigencia del regalo;
no publica automáticamente ni concede Pro o publicidad web. Puede retirarse
sin quitar las herramientas, conservando permisos de pago o piloto vigentes.
Suspensión, foto, consentimiento y moderación mantienen sus controles. Las
concesiones y sus reintentos se auditan con revisión; clientes administrativos
anteriores conservan la elección existente. Ervi conserva el piloto previo.
[Contrato](TRAINER_COMMERCIAL_CONTRACT.md#regalos-con-ficha-opcional-en-la-app--02112026).

**Favoritos y herramientas de la app · 02/11/2026:** Javier pide ampliar los
accesos y concreta que Ritmos y PAEF/PAFAS no deben repetirse como favoritos,
porque ya están en sus cards. Se ofrecen los tres destinos personales actuales,
Avisos, Citas, Formularios, Pruebas y Técnica del preparador, Notificaciones y
Conexiones. El usuario puede ordenar hasta cuatro, conservando su selección
anterior por cuenta. Las herramientas mantienen sus cards y ganan entradas
contextuales en la consulta de carrera y en las marcas correspondientes.
Actualiza el límite de favoritos de UI-026 sin cambiar pautas ni permisos.
[Recorridos y límites](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#favoritos-herramientas-y-presentación--02112026).

**Versión visible, fechas y equipo de ayuda · 02/11/2026:** Javier pide que cada
actualización funcional cambie también la versión visible. Esta entrega usa
`1.1.0+4` y se registra el criterio de incremento en AGENTS. La numeración se
actualiza con el acuerdo de publicaciones agrupadas del 19/12/2026. Las fechas
completas visibles siguen día-mes-año; las rutas y datos conservan ISO y su zona civil.
Incluye el chat con preparadores, que conserva la hora local y el mismo historial.
El contacto se presenta como «Equipo de ayuda de EntrenaOP» y se retira de las
condiciones el apartado de promociones que explicaba descuentos militares.
El canje condicionado de códigos ya previsto en Ajustes no cambia.
[Aplicación](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#favoritos-herramientas-y-presentación--02112026).

**Ficha del directorio incluida en el plan pagado · 02/11/2026:** Javier detecta
que su cuenta de prueba con Completo no puede publicar y pide resolverlo. Se
conecta en Dev la prestación ya acordada: Profesional y Completo incluyen ficha;
Básico la obtiene con su extra. Se exige cobertura pagada vigente y acceso
profesional habilitado, leyendo la oferta actual en lugar de la compra inicial.
Preparar o dejar pendiente un pago no concede el derecho; una bajada programada
conserva la cobertura actual hasta renovar. Se mantienen consentimiento, foto,
publicación voluntaria, moderación y el piloto individual existente. Un regalo
de herramientas no incluye ficha salvo elección expresa de ADMIN; no concede
Pro ni algoritmo. Continúa en pruebas,
sin cargos nuevos ni cambios en Stripe.
[Contrato y verificación](TRAINER_COMMERCIAL_CONTRACT.md#ficha-incluida-en-la-suscripción-pagada--02112026).

**Ajustes, ayuda y contacto de EntrenaOP · 02/11/2026:** Javier autoriza completar
Ajustes manteniendo Perfil deportivo y dispositivos a mano, con las cards del
proyecto. Cuenta y Pro, Ayuda e Información reutilizan suscripción, preferencias
de avisos, versión y salida. Se añaden FAQ y borrador de soporte revisable, con
diagnóstico mínimo opcional y copia/reintento. Autoriza crear `ayuda@entrenaop.es`:
se crea como alias del buzón operativo de Javier en Hostinger, sin nuevo plan.
Los documentos públicos de la versión de pruebas se leen también desde Pro y
antes de identificarse. Instagram, valoración y canje sólo aparecen con destino
configurado; no se aprueban precios militares, acreditación ni cobros reales.
La eliminación de cuenta no se simula: necesita un contrato de datos propio.
[Entrega y límites](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#ajustes-ayuda-y-contacto--02112026).

**Filtro de Añadir entrenamiento al día heredado de Biblioteca · 02/11/2026:**
Javier pide filtrar el selector y especifica reutilizar el filtro existente.
Se comparte la composición de búsqueda, tipo y duración de Biblioteca, junto
con su misma lógica de coincidencia. Se conservan Mis sesiones/Biblioteca,
versiones, fecha seleccionada y carga/reintento. Buscar no pauta ni inicia.
[Integración](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#filtro-compartido-al-añadir-sesiones--02112026).

**Día sin sesiones: agenda antes que estado del plan · 02/11/2026:** Javier
detecta que Inicio sustituye un día vacío por «Tu plan guardado» y Mi semana
mezcla ese vacío con activar preparaciones. El resumen de una fecha sin sesiones
debe decir «Hoy no tienes sesiones pautadas» o referirse al día seleccionado,
sin deducir descanso, falta de programa ni cambios de acceso. Se conserva la
ayuda del primer uso y una revisión deportiva real; un bloqueo comercial no
sustituye el resumen del día. Preparaciones y Entrenar conservan la gestión del
plan. Se mantienen sesiones, fechas, acciones y permisos.
[Presentación y límites](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#día-sin-sesiones--02112026).

**Catálogo profesional por unidades y descuento marginal · 02/11/2026:** Javier
aprueba configurar en Stripe sandbox y Dev cualquier cupo entero de 5 a 100.
Se conservan los importes de referencia en 5/10/20/50/100 y se añaden fronteras
en 35 y 75 con coste marginal decreciente; no se retarifan todas las plazas al
cruzar un tramo. El Básico con directorio mantiene +4,90 EUR/mes. Las cuatro
ofertas de cinco se reutilizan; las nuevas ofertas no reprician contratos,
pedidos ya preparados ni regalos de ADMIN. El ensayo activa herramientas y cupo:
Pro/directorio por plan y asistente siguen pendientes y deben indicarse como
tales en el portal y la web oculta. No se cambia la regla de transición mixta
ni se autorizan pagos reales.
[Catálogo, diferencias y fórmula](TRAINER_PRICING_DRAFT.md#catálogo-gradual-v3--02112026--autorizado-solo-para-pruebas).

**Acceso adaptativo sin Pro: consulta conservada e inicios bloqueados · 02/11/2026:**
Javier aporta un vídeo donde una cuenta Free consulta un plan antiguo y comienza
dos entrenamientos, y pide concretar si debe cerrarse todo el programa. El vídeo,
el código y entrenaop-dev confirman acceso Pro efectivo falso y permiso de inicio
de sesiones antiguas sin comprobar Pro. Generación/adaptación sí están protegidas.
El resumen muestra pausa comercial mientras la consulta lee el estado deportivo
guardado; ambos estados se presentaban de forma incoherente. Javier elige mantener
consulta e historial, exigir Pro vigente para nuevos inicios adaptativos y permitir
continuar y cerrar una ejecución ya abierta. Se aplica en el núcleo de servidor,
incluidos accesos por agenda, vista previa, plantilla y dispositivos, y la app
presenta el acceso sin modificar el estado deportivo. Tras probar el recorrido,
Javier pide suavizar el aviso: «Tu plan guardado» y «Guardado», con marcador,
sustituyen «Pro inactivo · Solo consulta». Se explica la necesidad de Pro junto
al inicio de entrenamientos, conservando los mismos derechos y recorridos.
Dev actualizado y verificado con ROLLBACK; interfaces y recorrido físico pendientes
de compilar e instalar desde Mac. La sesión del preparador y los recursos Free
mantienen sus derechos independientes.
[Diagnóstico, límites y propuesta](PRO_LAUNCH.md#revisión-del-inicio-adaptativo-sin-pro--02112026).

**Entrenar con la preparación como protagonista · 02/11/2026:** Javier aprueba
llevar a la app el prototipo con **Preparación, Programas y Disponibilidad**.
Preparación reúne objetivo y plan adaptativo en una única tarjeta; el resto de
objetivos se gestiona en un destino secundario. Programas conserva rutinas y
fases editoriales, separado del algoritmo y con Biblioteca como catálogo común.
Consultar el plan y sus semanas es una lectura independiente de activar,
revisar o retomar; estas acciones mantienen su flujo y derechos Pro. Un pausado
conserva la consulta de su pauta publicada aunque sus pendientes se hayan
retirado de la agenda. Se mantienen cards, desplazamiento interno, calendario,
editor de disponibilidad y procesos deportivos. Sustituye los nombres y el
reparto pendientes de las revisiones anteriores, sin alterar cuotas ni motor.
[Recorrido y comprobación](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#entrenar-preparación-programas-y-disponibilidad--02112026).

**Nombre visible Programas · 02/11/2026:** Javier corrige la propuesta de
Entrenar: la pestaña y sus textos deben decir **Programas**, sin «Guiados» ni
«programas guiados». Se corrige primero el prototipo y después se autoriza e
implementa el reparto descrito arriba.
La distinción de dominio respecto al plan adaptativo se conserva.
[Criterio de producto](PRODUCT.md#prioridad-del-recorrido-adaptativo--02112026).

**Revisión de precios y ampliaciones mixtas · 02/11/2026:** Javier reabre la
tabla de ensayo, cuestiona los 206,90 EUR de Completo/100 y pide estudiar cupos
elegibles de alumno en alumno, como los incrementos que recuerda del panel de
Harbiz. No aprueba una tarifa nueva ni una rentabilidad. También señala que el
cambio Completo/5 → Profesional/10 no permite incorporar más hasta renovar con
la regla actual. Se registra como limitación; separar ampliación inmediata de
bajada de nivel al renovar es una propuesta, pendiente de acordar su coste y
confirmación. No se alteran contratos ni pagos existentes por esta revisión.
[Borrador y propuesta de revisión](TRAINER_PRICING_DRAFT.md#revisión-abierta--02112026).

**Diferencias comerciales y descuento por volumen · 02/11/2026:** Javier pide
definir las prestaciones de cada nivel y cupos con un descuento lógico al crecer,
incluyendo su explicación en la web oculta. Se conserva el acceso a las
herramientas profesionales y al servicio asignado sin otro Pro obligatorio.
La curva v2 por unidades, sus importes y los niveles objetivo son propuestas
pendientes de aprobación y de contrastar costes; no sustituyen Stripe ni
conceden automáticamente Pro, directorio o algoritmo profesional.
[Matriz, curva y estado real](TRAINER_PRICING_DRAFT.md#propuesta-gradual-v2--02112026--pendiente-de-aprobar).

**Cambios de plan profesional y contraste de navegación · 02/11/2026:** Javier
autoriza cambiar nivel y plazas desde Trainer, solo en pruebas. Se adopta ampliar
o subir al confirmar el pago de la diferencia del periodo restante; cualquier
reducción de capacidad o prestaciones se programa para renovar. No se expulsan
alumnos: superar el nuevo cupo bloquea incorporaciones hasta liberar o ampliar.
Los regalos y la suspensión de ADMIN siguen independientes del pago. Las ofertas
iniciales de Checkout y el historial no se reescriben. El gris de la navegación
lateral se comparte entre ADMIN y Trainer en claro y oscuro, sin cambiar el
fondo del área de trabajo. [Contrato y comprobación](TRAINER_COMMERCIAL_CONTRACT.md#cambios-de-plan-y-plazas--02112026).

**Dispositivos visuales y ampliación de marcas · 02/11/2026:** Javier aporta un
vídeo de Kotcha y pide tarjetas visuales de relojes; reabre Huawei, Suunto,
Amazfit, Polar y COROS después de priorizar Garmin. Se conserva el editor común
y se distinguen lectura de resultados y envío/cambios/retirada por proveedor.
Garmin, Apple Watch y Salud mantienen sus recorridos; solo Dev ofrece un
desplegable de marcas en estudio, sin autorización ni soporte fingidos. La
aceptación física Apple pendiente se conserva. Siguiente bloque de ampliación:
confirmar acceso Huawei para España/UE y sus capacidades reales antes de activar
un conector. Javier confirma que no tiene cuenta HUAWEI Developer verificada;
el alta y la concesión son dependencias externas, no capacidades implementadas.
[Revisión, límites y secuencia](DEVICE_PROVIDER_EXPANSION_2026_11_02.md).

**El núcleo del deportista es la preparación adaptativa autónoma · 02/11/2026:**
Javier reafirma que el valor principal es el plan que planifica y adapta el
entrenamiento a su evolución sin depender de un preparador. Preparación y plan
son el objetivo personal y el entrenamiento que lo desarrolla; deben componer
una entrada principal coherente. Los guiados son un recorrido distinto: rutinas
repetibles o programas por fases. Se descarta presentar ambos como una colección
equivalente de programas y relegar la preparación a una configuración secundaria.
El catálogo/seguimiento sigue siendo una distinción válida, subordinada a esta
prioridad. El reparto concreto de pantallas sigue pendiente; se conserva el
motor, sus límites, el historial y los derechos comerciales actuales. En los
guiados por fases, el avance implementado se confirma por el usuario conforme
a instrucciones editoriales; una transición automática por marcas sería otro
contrato deportivo. [Criterio de producto](PRODUCT.md#prioridad-del-recorrido-adaptativo--02112026)
y [rectificación de navegación](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#rectificación-la-preparación-adaptativa-es-la-entrada-principal--02112026).

**Entrenar y Biblioteca: frontera reabierta · 02/11/2026:** Javier señala
redundancia entre el plan automático pausado en Planes, las preparaciones que
repiten su estado y la promoción de crear un plan adaptativo. También cuestiona
la distinción entre programas guiados en Entrenar y su catálogo en Biblioteca.
Se confirma en Flutter la repetición y que Añadir guiados abre el mismo catálogo.
Se recomienda separar contenido disponible de entrenamiento propio y unificar
el nombre visible del plan automático/adaptativo; el nuevo reparto sigue en
discusión, sin cambios de Flutter, permisos ni cuotas. Consultar un plan pausado
conservado no significa poder reactivarlo sin Pro. La regla vigente de guiados
sigue siendo un activo en Free; no se ha comprobado el estado de la cuenta citada.
[Diagnóstico y propuesta](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#entrenar-y-biblioteca-revisión-del-modelo--02112026).

**Perfil, Ajustes y acceso profesional aprobados · 01/11/2026:** tras probar la
app, Javier rechaza el selector Personal/Entrenador de la cabecera y pide una
entrada más discreta, posiblemente desde Perfil. Corrige el término visible a
preparador. La referencia aportada separa Perfil de Ajustes mediante un engranaje.
Javier autoriza conservar Perfil como destino personal/deportivo, alojar Ajustes
dentro y ofrecer en Perfil «Entrar como preparador», con retorno explícito al
entrenamiento personal y avisos profesionales separados. Corrige que Dispositivos
y conexiones debe permanecer directamente accesible en Perfil. Se reutilizan
los procesos existentes de edición, suscripción y salida, sin cambiar permisos.
[Referencia, diagnóstico y propuesta](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#revisión-de-perfil-y-acceso-profesional--01112026).

**Consulta completa del entrenamiento y nombres comprensibles · 01/11/2026:**
Javier confirma que consultar el entrenamiento pautado antes de empezarlo es
imprescindible y autoriza completar la vista previa con su versión exacta. Leer
no crea ejecuciones ni cambia la pauta. Comenzar es una acción separada y valida
el contenido revisado. Javier rechaza «receta» y después «detalle de la sesión»:
la interfaz usa Ver entrenamiento, Entrenamiento y Pautado / Realizado. Se aplica
a la app, Trainer y componentes compartidos, sin renombrar contratos técnicos.
[Contrato, recorrido y comprobación](SCHEDULED_WORKOUT_PREVIEW_2026_11_01.md).

**Reparto del deportista aprobado · 01/11/2026:** Javier autoriza llevar a la
app la propuesta conservando su estética, procesos y arquitectura. Inicio
mantiene semana y cards; Entrenar abre en Planes y permite deslizar entre Planes,
Preparaciones y Disponibilidad, con acceso al calendario común y el editor real.
Biblioteca conserva sus funciones. Preparador aloja búsqueda, seguimiento y el
indicador de novedades; Perfil reúne cuenta y acceso a Evolución. El cambio
Personal/Entrenador sigue visible y conserva el contexto. Se mantienen URLs,
datos, permisos y procesos deportivos; comenzar una pauta requiere su botón
explícito. Esta decisión sustituye el carácter pendiente de las propuestas
visuales siguientes. [Implementación y límites](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#reorganización-aprobada--01112026).

**Criterios tras probar la propuesta visual · 01/11/2026:** Javier mantiene la
semana de Inicio y pide resolver su repetición al entrar en Entrenar, conservando
acceso al calendario. Valora Planes, Preparaciones y Disponibilidad con
desplazamiento interno; esta última debe reutilizar el editor completo actual.
Biblioteca queda fuera del rediseño de este bloque. Preparador debe permitir
buscar sin vínculo y alojar el indicador de novedades en su pestaña. El cambio
de espacio profesional debe conservar la rapidez del selector actual. Se
mantienen procesos deportivos, datos y permisos. Abrir Entrenar en Planes con
acceso a la misma semana y aligerar el selector son recomendaciones pendientes
de aceptación, sin cambios todavía en Flutter.
[Impresiones y siguiente revisión](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#impresiones-del-segundo-prototipo--01112026).

**Identidad de Inicio y referencia de navegación interna · 01/11/2026:** Javier
descarta el Inicio simplificado del primer prototipo y pide conservar la estética
y las cards existentes. Valora los pendientes, teniendo en cuenta la tarjeta
compacta actual de novedades del preparador. Aporta un vídeo como referencia para
una fila de accesos desplazable dentro de una sección, manteniendo la barra
inferior. Mi plan y Preparador deben tener cometidos distintos. Se revisa la
propuesta con esos accesos dentro de Entrenar y Evolución dentro de Perfil, a
sugerencia suya. Las cinco entradas inferiores y el reparto interno siguen
pendientes de aceptación; no autorizan todavía cambios de navegación en Flutter.
[Propuesta y límites](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#referencia-visual-y-ajuste-de-la-propuesta--01112026).

**Revisión global de navegación del deportista · 01/11/2026:** Javier aclara
que los puntos 1 y 2 de la revisión no abarcan su malestar: señala más recorridos,
botones y mezclas entre entrenador, Mi plan y otros espacios. Rechaza como
solución satisfactoria el acceso a Perfil en la cabecera. Se reabre esa parte de
TRN-025; la ubicación alternativa de Perfil y la nueva distribución se concretarán
antes de implementarlas. El siguiente trabajo es revisar el reparto completo de
tareas del deportista y distinguir su preparador del trabajo con alumnos propios.
La corrección técnica de carga de agenda ya entregada conserva su alcance.
[Criterio y propuesta abierta](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md#revisión-global-abierta--01112026).

**Agenda independiente del catálogo · 01/11/2026:** Javier autoriza corregir
el punto 3 de la revisión transversal mientras prueba los puntos 1 y 2. Mi semana
consulta las sesiones sin esperar a las bibliotecas pública/personal. Estas se
cargan al abrir Añadir entrenamiento; su fallo muestra aviso y reintento en el
selector, sin ocultar la agenda ni impedir empezar una sesión pautada. Se conserva
la recuperación del programa antes de consultar la semana. No cambia la jerarquía
de Mi plan ni el comportamiento de tocar una tarjeta.
[Contrato y comprobación](UX_REVIEW_2026_10_09.md#agenda-independiente-del-catálogo--01112026).

**Suspensión profesional y retirada de regalos · 01/11/2026:** Javier confirma
dos acciones independientes en ADMIN. Retirar la concesión manual conserva
el acceso derivado de un pago vigente. Suspender al entrenador bloquea sus
funciones y consultas profesionales aunque pague, con motivo, auditoría,
revisión esperada y reactivación expresa. Una renovación o un regalo no levantan
la suspensión. Reactivar recalcula las coberturas vigentes, sin regalar ni
prorrogar servicio. Conserva historial, vínculos, sesiones de deportista y
Pro personal. La suspensión no cancela ni reembolsa
automáticamente una suscripción; su gestión propia sigue accesible. Se aplica
solo en Dev. [Acceso y permisos](TRAINER_ACCESS_2026_10_20.md#suspensión-profesional-y-concesiones-manuales--01112026).

**Planes y cupos en sandbox · 31/10/2026:** Javier autoriza preparar la tabla
provisional para probar registro, pago y habilitación profesional, sin cobros
reales. Se crean veinte precios mensuales de prueba: Básico, Profesional,
Completo y Básico con directorio, cada uno con 5/10/20/50/100 plazas. El ensayo
activa únicamente acceso profesional y cupo; Pro y elegibilidad comercial del
directorio siguen pendientes de conectar. El selector lo explica expresamente.
La oferta de un pago pendiente queda fijada para evitar continuar otro importe.
El ensayo previo de 1 EUR se conserva, sin mostrarse como nueva tarifa junto al
catálogo moderno. Antes de vender se revisarán la curva de precio por alumnos,
impuestos, cambios y coberturas. [Precios](TRAINER_PRICING_DRAFT.md) y
[contrato](TRAINER_COMMERCIAL_CONTRACT.md).

**Calentamientos y elección en el creador · 31/10/2026:** Javier pide abrir el
selector desde «Elegir ejercicio», mostrar inicialmente la configuración del
bloque y reutilizar calentamientos predeterminados. Trainer y ADMIN consumen
el mismo editor. El catálogo autorizado exige identidad y MFA; el preparador
necesita acceso profesional de autoría. Insertar copia los bloques de una
versión publicada a la receta privada, conservando sus dosis sin enlazar o
modificar el original oficial. No amplía permisos de administración ni cambia
el contrato de programas privados. [Entrega](TRAINER_PLATFORM.md).

**INT-023 · 31/10/2026 · primera recepción Apple comunicada:** Javier confirma
SE de segunda generación con watchOS 26.6, autorización de programación y
visualización de una pauta enviada manualmente con fecha y pasos. La ejecución
es ficticia; no se acredita resultado deportivo ni cierre semanal. Confirma
después que la actividad aparece en Fitness y que la leyó y guardó en EntrenaOP.
Pide automatizar el retorno y compartir el resultado con el preparador. Se
implementa en Dev una activación por cuenta y recogida al arrancar/reanudar la
app, mediante referencia exacta de WorkoutKit y revalidación en servidor. La
semana y Trainer reciben el resumen; el historial general sigue privado. No se
deducen resultados por series ni RPE ni cierre semanal a partir de los totales.
Prueba automática en el iPhone recompilado todavía pendiente.
[Alcance de la prueba](DEVICE_APPLE_WATCH.md).

**Contactos, avisos e invitación · revisión del 31/10/2026:** Javier señala que
el aviso aparece en Conversaciones mientras la solicitud está en otra bandeja,
pide aclarar cuándo se puede escribir y cómo pasar de contacto a alumno. La
corrección en Trainer reúne Alumnos y Contactos en una sola entrada Conversaciones, con
contadores por pestaña y acceso directo desde el aviso. Desde el chat aceptado,
«Invitar como alumno» abre el flujo existente por correo y enlace personal;
la persona invitada conserva su aceptación y los límites vigentes. El primer
contacto muestra estados explícitos de espera, rechazo y bloqueo. Se conserva
el mismo chat y su historial. [Contrato](TRAINER_PLATFORM.md#primer-contacto-en-el-chat-existente--31102026).

**Directorio y planes · acuerdo del 31/10/2026:** Javier confirma directorio
incluido en Profesional y Completo, y complemento opcional de pago en Básico.
Sustituye la exclusión absoluta del Básico acordada el 30/10. Comprar el derecho
no publica la ficha: se conservan consentimiento por canal, elegibilidad y
moderación. No concede Pro ni algoritmo, no fija importes, cupos ni posiciones
preferentes y no cambia cuentas ni ofertas existentes. Toda preparación comercial
continúa en pruebas. [Borrador de precios](TRAINER_PRICING_DRAFT.md).

**Contacto por el chat existente · 31/10/2026:** Javier confirma ampliar el
directorio con «Contactar en EntrenaOP» y probarlo con Isabel y su cuenta.
El solicitante envía un primer mensaje; el preparador acepta, rechaza o bloquea
y no se permite insistir mientras esté pendiente. Aceptar hablar no crea un
vínculo de alumno ni concede acceso a entrenamientos o historial. Se mantienen
las dos plazas de preparador al formalizar el vínculo. Se reutilizan interfaz,
almacén y mecanismos de envío/lectura del chat existente; al crear el vínculo,
la conversación continúa con sus mensajes previos. Correo y WhatsApp siguen
disponibles. Permisos, límites y denuncia se comprueban en servidor. Clean
Architecture y conservación del trabajo de los otros chats son requisitos
expresos. La entrega `70f0b4f4` está validada, publicada en Dev y habilitada en
la ficha de Javier; queda la aceptación real con Isabel.
[Contrato](TRAINER_PLATFORM.md#primer-contacto-en-el-chat-existente--31102026).

**Búsqueda completa en Trainer · 31/10/2026:** Javier pide buscar sesiones y
programas en toda la biblioteca, sin cargar previamente las páginas. Las
consultas y filtros se aplican en servidor antes de paginar, conservando MFA,
propiedad, papelera y separación de variantes individuales. Se reutilizan
bibliotecas y selectores; las pulsaciones se agrupan y las respuestas antiguas
se descartan. La prueba real de pautas de Ervi y seguimiento de Isabel se prevé
para la semana del 2 al 8 de noviembre; no se acredita con pruebas automáticas.
[Contrato](TRAINER_PLATFORM.md#búsqueda-completa-de-biblioteca--31102026).

**Planificación por grupos · 31/10/2026:** Javier pide cerrar el recorrido de
planificar para varios alumnos, revisar fechas/coincidencias, adaptar a uno,
comprobar avisos agrupados y revisar resultados. Se reutilizan los envíos
atómicos, sus huellas/UUID, las copias semanales y las variantes individuales.
La propuesta de fechas del programa comparte la separación de dos días civiles
que ya usa el envío individual; las fechas existentes solo se reemplazan con
confirmación. El recibo permite visitar la planificación de cada destinatario
en la primera semana enviada y regresar al mismo recibo. No se añaden permisos,
contratos SQL, algoritmo adaptativo ni repeticiones por duración de fase.
[Recorrido](TRAINER_PLATFORM.md#planificación-de-grupos-y-revisión-por-alumno--31102026).

**Web comercial privada · planteamiento del 31/10/2026:** Javier propone hacer
la web con el chat de webs y mantenerla privada durante el desarrollo. Se prepara
un alcance para una copia separada con contraseña y HTTPS, complementada por
`noindex`, reutilizando Dev y los circuitos de Trainer. Subdominio, despliegue y
contraseña de esa copia no se crean en este bloque; tampoco se activa producción
ni cobros reales. Javier pide contrastar además el chat «Valorar portal de
entrenadores»: la web reutiliza su directorio y respeta consentimiento por canal;
el piloto con visibilidad en app no autoriza publicación web.
El 31/10 Javier confirma dejar la implementación de la web al otro chat;
este chat continúa con el cierre de Trainer y sus contratos de integración.
[Guía para el chat de webs](WEBSITE_PRIVATE_PREVIEW.md).

**Portátiles, calendario y columnas · 31/10/2026:** Javier pide reducir el alto
del calendario en 14 pulgadas y dar espacio al área de propiedades de los
creadores de Trainer y ADMIN. Agenda ofrece altura automática (compacta en
ventanas de menos de 900 píxeles lógicos de alto), mes compacto y mes amplio.
Compacto conserva letra y tira de alumno/sesión, con acceso a las demás entradas
del día. El marco compartido permite ajustar biblioteca y propiedades mediante
separadores, teclado y restablecimiento. Propiedades parte de 400 px y biblioteca
de 196 px; se acotan sin aplastar el lienzo. Preferencia local a la página, sin
modelo, permisos, dependencias ni configuración por cuenta nuevos.
[Presentación](TRAINER_DESKTOP_2026_10_25.md#portátiles-densidad-y-columnas-ajustables--31102026).

**Cierre del recorrido profesional · 31/10/2026:** Javier pide completar los
cinco ajustes propuestos de Agenda → ficha → resultados. La ficha muestra un
resumen de las pautas visibles de la semana, pendientes de revisión cargados y
objetivo de oposición compacto. Los cambios de área conservan debajo la agenda
o bandeja de origen y respetan las guardas de salida. El resumen compartido de
resultados distingue diferencias medidas, datos ausentes y condiciones a revisar;
AMRAP conserva su agregado de rondas, sin inventar series ni una nota deportiva.
«Revisar y siguiente» confirma el guardado y la revisión vigente antes de buscar
otra pauta: del mismo alumno en la ficha, o de cualquier alumno en la bandeja
general. La paginación parcial no se presenta como bandeja vacía. Se reutilizan
operaciones, MFA, permisos, UUID y revisión de resultados existentes, sin SQL ni
dependencias nuevas. [Contrato](TRAINER_PLATFORM.md#ficha-resultados-y-revisión-continua--31102026).

**Fotos personales de usuarios · 31/10/2026:** Javier aclara que la petición de
Ervi es para las cuentas de los usuarios de la app, para reconocer a sus alumnos
en Trainer, y confirma la propuesta: foto opcional para todos los planes,
selección/encuadre/cambio/retirada desde Perfil, iniciales como alternativa y
uso en listado y ficha de alumnos. Visibilidad limitada al titular y a sus
preparadores/alumnos vinculados y autorizados; la foto personal es independiente
de la ficha pública del directorio. Tratamiento de imagen reutilizado, archivos
privados y permisos en servidor, con Clean Architecture y sin paquetes nuevos.
[Contrato y entrega](PRODUCT.md#fotos-personales-de-los-usuarios--31102026).

**Agenda y seguimiento directo · 31/10/2026:** Javier confirma unificar la
asignación de sesión, alumno y fecha en una confirmación, sin volver a elegir
la sesión arrastrada ni el alumno ya filtrado. La sesión del calendario abre
un panel lateral en escritorio y una hoja de consulta en pantallas estrechas,
con receta, resultados y las acciones existentes. Al cerrar o volver desde la
ficha/resultados se conserva periodo, filtros y posición. Se reutilizan lectores,
operaciones, protección de reintentos y permisos; las pautas de otros preparadores
siguen siendo de consulta. Sin cambios de esquema, derechos ni dependencias.
[Contrato](TRAINER_PLATFORM.md#agenda-y-seguimiento-directo--31102026).

**Análisis visual de carrera · 30/10/2026:** Javier aprueba gráfico por repetición
frente a la franja pautada, consulta al tocar/pasar el ratón y resumen de ritmo
medio, extremos y regularidad. Se comparte cálculo en `workout_core` y presentación
en `workout_editor_ui`, para Trainer, consulta profesional móvil e historial del
deportista. Las fases y huecos se conservan; la regularidad se limita a recetas
equivalentes. No se modifican datos, permisos ni dependencias.
[Contrato](TRAINER_PLATFORM.md#gráfico-de-ritmos-y-regularidad--30102026).

**TRN-033 · agenda general y pautas recibidas · 30/10/2026:** Javier pide ver
las sesiones de sus preparadores también en Agenda, además de Para mí. Se
reutiliza el lector autorizado del calendario personal; cada pantalla conserva
su presentación. Las pautas recibidas identifican al autor y son de consulta:
no adquieren acciones de arrastre, adaptación o retirada. Las autoasignaciones
no se duplican y los otros alumnos no reciben acceso a esta planificación.
[Alcance](TRAINER_SELF_TRAINING.md#agenda-general-y-pautas-recibidas--30102026).

**TRN-033 · consulta móvil de pautas recibidas · 02/11/2026:** Javier detecta
que la tarjeta recibida de Ervigio no abre desde Agenda. Estar pendiente o
pertenecer a otro preparador no impide consultar el entrenamiento propio:
faltaba conectar la pulsación en móvil. Se abre el entrenamiento pautado con
el lector compartido existente y la identidad personal fijada; volver conserva
la agenda. No se conceden acciones profesionales sobre una pauta ajena.
[Corrección y regresiones](TRAINER_SELF_TRAINING.md#consulta-de-pautas-recibidas-en-móvil--02112026).

**Tema claro profesional · 30/10/2026:** Javier pide modo claro en Trainer y
ADMIN para trabajar con mucha luz, con selector junto a la calculadora y la
misma identidad visual. Oscuro sigue siendo el valor inicial; la elección se
guarda por navegador y origen, fuera de la cuenta y de los permisos. Ambos
portales reutilizan paletas, preferencia y botón en `entrena_ui`; los creadores
y la calculadora compartidos adaptan sus colores sin duplicarse. El deportista
conserva su modo actual. [Diseño y contrato](VISUAL_DESIGN.md#tema-claro-profesional--30102026).

**TRN-033 · ajuste de «Para mí» · 30/10/2026:** Javier confirma consultar en
Trainer también las sesiones que le pauta su preparador y navegar por otras
semanas. Se reutiliza el calendario propio completo, con autor visible y las
pautas ajenas en solo lectura; no se amplían permisos ni se modifica el vínculo.
Los controles de semana permanecen visibles al desplazar la planificación y
permiten saltar a una fecha. [Contrato y verificación](TRAINER_SELF_TRAINING.md).

**TRN-048 · planificación ligera desde el móvil · 30/10/2026:** Javier
confirma ampliar el modo Entrenador con biblioteca, vista previa y asignación de
sesiones desde ficha/agenda, y las acciones de seguimiento propuestas. La agenda
móvil incorpora día, semana y mes, actividad por alumno, citas y filtros; se
prioriza elegir fecha y confirmar frente a trasladar el escritorio al teléfono.
Se reutilizan las operaciones y permisos de Trainer, incluida la ficha propia
sin plaza, sin importar `trainer_app` ni añadir roles o derechos. La ficha reúne
las acciones secundarias en «Más». Permite consultar ejercicios oficiales/propios
con fotos y demostraciones, notas privadas y formularios guardados. Repetir una
sesión crea una nueva pauta con una versión disponible; no reactiva una retirada
ni modifica el historial. Los creadores completos, programas y operaciones
masivas permanecen en web. Durante la prueba, Javier confirma retirar sesiones
también desde la agenda móvil: se expone el acceso en el menú de cada sesión,
reutilizando la confirmación, permisos y protección del historial existentes.
Sin cambios SQL, dependencias ni producción.
[Contrato responsable](TRAINER_MOBILE_WORKSPACE.md#planificación-ligera--trn-048--30102026).

**TRN-047 · consulta profesional móvil · 30/10/2026:** Javier pide revisar y
pulir el espacio Entrenador de la app porque en iPhone los textos y proporciones
no encajan. Se mantiene la consulta rápida y el seguimiento en móvil; los
creadores y la gestión completa siguen en web. El ajuste es de presentación:
tema local al espacio profesional, tarjetas flexibles, resumen breve, ficha con
acciones directas y una sola lista para cabecera y resultados. El selector entre
espacios usa un menú si la anchura o el texto ampliado no permiten los segmentos;
conserva ambas rutas y los avisos, sin recortar la escala de accesibilidad.
No cambia cuentas, MFA, permisos, contratos de datos ni cuotas. Javier descarta
usar el Samsung en esta revisión; no se genera APK y queda pendiente comprobar
la nueva compilación en el iPhone físico.
[Alcance y evidencia](TRAINER_MOBILE_WORKSPACE.md#ajuste-de-consulta-móvil--trn-047--30102026).

**TRN-046 · limpieza protegida de medios · 29/10/2026:** Javier autoriza
eliminar imágenes y vídeos que ya no tengan usos para recuperar cuota, incluida
la imagen de un ejercicio propio que ya ha purgado. La papelera conserva los
archivos necesarios para restaurar. La purga definitiva encola sus medios;
el servidor protege versiones, trabajos abiertos, recetas, asignaciones y
ejecuciones históricas. La cuota solo se libera cuando el proveedor confirma
el borrado; fallos o resultados inciertos quedan pendientes y se reintentan.
Las demostraciones sueltas de la biblioteca no se consideran basura por no
estar enlazadas. La técnica vinculada a una ejecución se conserva. Un barrido
explícito permite recuperar reservas abandonadas antiguas; no se vacían buckets
ni se habilita borrado libre desde Flutter. Implementado y validado en Dev;
la publicación web se acredita en el contrato responsable.
[Contrato responsable](TRAINER_PLATFORM.md#limpieza-protegida-de-medios--trn-046).

**TRN-045 · gestión y borrado de contenido · 29/10/2026:** Javier confirma
papelera, recuperación y borrado definitivo de sesiones, ejercicios y programas
en Trainer y lo que faltaba en ADMIN, reutilizando componentes y protegiendo lo
asignado y el historial. Trainer retira/restaura familias completas de versiones;
no promociona versiones antiguas ni borra pautas del calendario por retirar una
plantilla. La purga comprueba referencias en servidor y conserva recibos para
que un reintento no resucite contenido eliminado. ADMIN incorpora ejercicios al
ciclo y conserva el contrato previo de sesiones/programas. Un ejercicio oficial
recuperado queda retirado hasta revisión y «Guardar y publicar». Los medios se
conservan con su contabilidad independiente. Implementación y migración solo
en Dev; comprobaciones y publicación se detallan en el documento responsable.
No es una orden para eliminar contenido existente por iniciativa del agente.
[Contrato y evidencia](TRAINER_PLATFORM.md#gestion-de-la-biblioteca--trn-045--29102026).

**TRN-044 · filtros por contenido de las sesiones · 29/10/2026:** Javier pide
agrupar por fuerza/carrera y encontrar sesiones por sus formatos internos
(AMRAP, Tabata, EMOM, etc.), sin depender del título. Trainer añade filtros
combinables y búsqueda en descripción, bloques y nombres de ejercicios en la
biblioteca, agenda, planificación individual y selector de asignación. La
lectura amplía cada página autorizada con una consulta por lote; no descarga
series ni cambia sesiones, cuotas, permisos, SQL o clasificación deportiva.
Los filtros se aplican a las sesiones cargadas y conservan «Cargar más».
[Contrato](TRAINER_PRIVATE_WORKOUTS.md#busqueda-en-el-contenido--29102026).

**TRN-043 · selección y organización de ejercicios · 29/10/2026:** Javier pide
fotos y distinción entre EntrenaOP y ejercicios propios dentro del creador,
iconos deportivos en sesiones y una forma compartida con ADMIN de agrupar la
biblioteca. Se conectan origen y fotografías al selector y al panel de arrastre.
Las etiquetas privadas existentes se presentan como colecciones con contador
y vista sin agrupar; se crean al etiquetar el primer ejercicio, pueden
solaparse y se usan también en los filtros del creador. No se añaden carpetas
vacías, jerarquías, duplicados ni permisos nuevos. Se mantienen los filtros
de músculo/material del selector y la edición de clasificación deportiva.
[Detalle y límites](TRAINER_PRIVATE_EXERCISES.md#colecciones-y-seleccion-dentro-del-creador--29102026).

**TRN-042 · catálogo y fotografías en Trainer · 29/10/2026:** Javier pide ver
las fotos en la biblioteca profesional y consultar también los ejercicios de
EntrenaOP para evitar creaciones duplicadas. Dos vistas separan ejercicios
privados y catálogo oficial publicado; las fichas muestran técnica, foto
ampliable, material y vídeo bajo demanda. Los oficiales son de solo consulta y
se reutilizan por su ID en sesiones/programas sin copiarlos ni consumir cuota
privada. Se conserva la edición versionada de los propios y no se amplían
permisos de ADMIN, datos de otros profesionales ni catálogos sin publicar.
[Implementación](TRAINER_PRIVATE_EXERCISES.md#biblioteca-visual-y-catalogo-oficial--29102026).

**COM-022 · contratación del panel en sandbox · 28/10/2026:** Javier autoriza
continuar servidor y contratación de Trainer, activando el acceso tras pago
confirmado exclusivamente en pruebas. Se aplica un catálogo privado de ensayo
de 1 EUR mensual y cinco plazas, identificado como simulado; no fija precios
comerciales. Se conservan registro web, MFA, derechos manuales independientes,
historial y relaciones existentes. El retorno del navegador no acredita pago.
[Implementación y límites](TRAINER_COMMERCIAL_CONTRACT.md#contratacion-propia-en-dev--28102026).

**TRN-041 · citas con alumnos · aprobado el 28/10/2026:** Javier confirma
implementar citas con hora y duración en la agenda, arrastre y avisos al alumno,
conservando las sesiones sin hora. Son privadas entre autor y alumno; otro
preparador del alumno no hereda motivo, ubicación ni enlace. El alumno elige
recordatorio (apagado por defecto, 30 min o 24 h antes), separado del aviso de
cambio y sujeto a consentimiento y descanso. Se conservan cancelaciones e
historial. Google Calendar y exportación externa quedan fuera de esta entrega.
[Contrato, implementación y límites](TRAINER_APPOINTMENTS.md).

**INT-023 · 28/10/2026 · comienzo Apple Watch autorizado:** después del recorrido
Garmin, Javier pide comenzar Apple manteniendo Clean Architecture y el editor común.
Se utiliza WorkoutKit desde el iPhone emparejado, con primera entrega de carrera
exterior en Dev, autorización explícita y la política comercial compartida.
No exige claves Garmin ni cambia el mínimo general de iOS. Envío automático,
fuerza y asociación automática de resultados Apple no quedan acreditados por este
primer adaptador. El bloque sigue abierto para aceptación física en el Ultra.
[Contrato y límites](DEVICE_APPLE_WATCH.md).

**COM-022 · conexión Stripe de pruebas autorizada · 28/10/2026:** Javier confirma
conectar ChatGPT exclusivamente al «Entorno de prueba de EntrenaOP», con escritura
en Checkout, Connect sandbox, clientes, portal, productos, precios, suscripciones
y webhooks; lectura de cuenta, saldo, eventos, facturas, intentos y métodos de
pago. El complemento figura instalado y el panel acredita el sandbox. Connect
guarda el modelo de cobro directo del entrenador a sus alumnos. Esto no fija
comisiones, no conecta credenciales al servidor ni habilita pagos reales.
[Evidencia y límites](TRAINER_COMMERCIAL_CONTRACT.md#conexion-del-entorno-de-pruebas--28102026).

**TRN-040 · piloto con Javier y Ervi · 31/10/2026:** Javier aprueba habilitar
el ensayo inicialmente propuesto para su cuenta e incluye a Ervi para comparar
preparadores y filtrar por localidad. Ambos tendrán permiso individual y
temporal solo en Dev, hasta el fin del ensayo vigente de Javier; no se alteran
planes, ofertas ni pagos. La ficha será solo app, accesible a usuarios
identificados con correo confirmado, incluida Isabel. Cada titular conserva
su ficha y acepta/publica desde Trainer; no se acepta ni publica en su nombre.
Aprueba contacto externo, ausencia de vínculo automático, dos preparadores por
alumno, publicación directa con denuncias y condiciones/información de privacidad
específicas, con aceptación versionada y fecha. Ervi dispone de acceso profesional
pero no de una contratación propia: participa en el mismo periodo de piloto.
[Contrato del piloto](TRAINER_PLATFORM.md#piloto-con-javier-y-ervi--31102026).

**TRN-040 · preparación del piloto propio · 31/10/2026:** Javier solicita
comenzar el piloto con su cuenta y comunica que ha rellenado la ficha pero no
consigue subirla. Se comprueba solo en Dev: publicación deshabilitada, única
oferta de ensayo sin derecho de directorio, una foto subida y ninguna ficha
persistida. La cuenta propietaria de la foto tiene periodo comercial de ensayo
vigente. El fallo de guardado debe diagnosticarse aparte de la habilitación
comercial; se solicita el mensaje mostrado, preservando el formulario abierto.
No se aprueban todavía tarifas, equivalencias del ensayo con planes reales,
excepciones al pago ni textos nuevos. Empezar con Javier no habilita a Ervi ni
publica datos automáticamente; la visibilidad y aceptación siguen siendo
explícitas. [Preparación del piloto](TRAINER_PLATFORM.md#preparación-del-piloto-con-javier--31102026).

**TRN-040 · inicio de implementación Dev · 30/10/2026:** Javier autoriza pasar
de diseño a primera entrega y pide preservar el trabajo simultáneo de
Arquitectura. Se implementan dominio/puertos/adaptador/interfaz separados en
`trainer_access/directory`, navegación siempre visible, ficha/buscador,
favoritos, contactos externos, editor Trainer y denuncias con resolución ADMIN.
La migración se aplica solo en Dev, con fotos privadas y derechos comprobados
en servidor. Publicación y derecho de las ofertas existentes quedan apagados
hasta concretar catálogo y textos; no se modifican las cuentas del piloto.
El contrato SQL con ROLLBACK pasa sobre el esquema aplicado; la aceptación real
y la habilitación de fichas no se declaran cerradas.
[Entrega, comprobaciones y siguiente paso](TRAINER_PLATFORM.md#primera-entrega-técnica--30102026).

**TRN-040 · navegación y publicación confirmadas · 30/10/2026:** Javier acuerda
Preparador siempre visible en el espacio personal, sin exigir vínculo ni
contenido recibido, para buscar profesionales; se priorizan los preparadores
actuales. Confirma publicación directa con denuncias, sin aprobación humana
previa obligatoria y conservando elegibilidad, aceptación y controles de acceso.
Revisión, retirada y restitución por incidencias quedan por concretar.
[Contrato del directorio](TRAINER_PLATFORM.md#directorio-profesional-futuro--trn-040--28102026).

**TRN-040 · Clean Architecture reafirmada · 30/10/2026:** Javier exige mantener
Clean Architecture al implementar el directorio: dominio independiente,
contratos hacia dentro y separación de datos/presentación según los patrones
vigentes. Permisos y derechos comerciales se hacen cumplir en servidor.
No se crean capas preventivas ni se implementa el directorio en esta tarea.
[Criterio y límites](ARCHITECTURE.md#clean-architecture-aplicada-a-entrenaop).

**TRN-040 · formulario de denuncia adaptable · 02/11/2026:** Javier señala
el solapamiento de los campos en la ficha del preparador. Se separan los campos
y sus etiquetas, se adapta el selector a motivos largos y se mantiene el
controlador hasta desmontar el diálogo. Cancelar con teclado no envía una
denuncia ni provoca errores de ciclo de vida. No cambian motivos ni permisos.
[Corrección visual](TRAINER_PLATFORM.md#formulario-de-denuncia-en-móvil--02112026).

**TRN-040 · concreción futura · 30/10/2026:** Javier plantea publicidad para
planes profesionales pagados intermedio/superior, excluyendo el básico; pérdida
de elegibilidad oculta/suspende la ficha. No se aprueban catálogo ni precios.
Confirma favoritos, campos de ficha con precio opcional, visibilidad elegida
solo app o también web con aceptación expresa y búsqueda accesible sin vínculo.
El piloto será Javier y Ervi. Prefiere evitar revisión manual de cada alta y
propone denuncias y asistencia automática futura, cuyos flujos quedan por
definir; no hay supervisión permanente configurada. La gestión por ADMIN se
acepta como dirección, pero su alcance y excepciones comerciales quedan
pendientes: no se aprueba anunciarse gratis por un regalo. Solo app requiere
acceso autorizado, también en enlaces/favoritos; no basta abrir la web pública.
No se implementa, activa, automatiza ni habilita ninguna cuenta.
[Acuerdos y cuestiones pendientes](TRAINER_PLATFORM.md#concreción-del-30102026--pendiente-de-implementación).

**TRN-040 · 28/10/2026 · directorio profesional futuro:** Javier confirma
registrar para más adelante un directorio voluntario de entrenadores en la web,
con ampliación posterior a centros. Prevé descubrir profesionales desde
«Mi preparador», con ficha, foto, descripción y especialidades. El contacto
inicial será externo, sin usar por ahora el chat de la app; el profesional elige
publicar correo profesional, web o WhatsApp, sin exponer por defecto su correo
privado de acceso. Javier aprueba también presentación libre con campos comunes
y servicios concretos, disponibilidad/pausa, enlace compartible, prioridad de
vínculos actuales con entrada «Buscar preparador» y arranque con un grupo pequeño
de profesionales activos. El uso de EntrenaOP se distingue de titulaciones
verificadas; criterios de revisión/retirada pendientes. Se mantiene
el máximo vigente de dos preparadores externos activos por alumno: buscar o
contactar no crea un vínculo ni concede acceso a sus datos. No se implementa
ahora ni desplaza el bloque comercial en curso. Tarifas, publicación, revisión,
orden de resultados y gestión de centros quedan por definir. Tener dos
preparadores no sustituye ninguno automáticamente; se informará del límite
antes de aceptar un tercero.
[Alcance y acuerdos futuros](TRAINER_PLATFORM.md#directorio-profesional-futuro--trn-040--28102026).

**COM-022 · reglas iniciales confirmadas · 28/10/2026:** Javier aprueba acceso
profesional tras pago confirmado, cancelación al final del periodo pagado,
conservación independiente de regalos/accesos de ADMIN y reducción de cupo sin
expulsar alumnos automáticamente. Son reglas aprobadas para la integración;
no se presentan como implementadas por el adaptador sandbox existente. Precios,
comisiones, prorrateos y gestión del exceso de cupo siguen por concretar. No se
habilita producción ni se aceptan claves live.
[Contrato comercial](TRAINER_COMMERCIAL_CONTRACT.md#reglas-iniciales-aprobadas--28102026).

**COM-022 · 28/10/2026 · contratación profesional web y Pro en tiendas:** Javier
pide retomar los pagos y distinguir dos entradas en la web pública: herramientas
para entrenadores y entrenamiento propio con la app/algoritmo. Se toma como flujo
inicial la contratación profesional en web y Pro personal mediante las tiendas
existentes/RevenueCat. El alumno que paga a su preparador conserva un circuito
separado y no necesita otro Pro para recibir lo pautado. Javier inicia el alta de
Stripe; la integración de pruebas se prepara sin activar cobros reales. No quedan
aprobados precios profesionales, comisiones, prorrateos, impago ni precedencia de
concesiones manuales. El módulo móvil profesional sigue siendo de consulta.
La cuenta Stripe, los productos reales de prueba y sus credenciales aún no están
conectados al servidor. No se declara un portal de compra terminado.
[Estado técnico y siguientes dependencias](TRAINER_COMMERCIAL_CONTRACT.md#preparacion-stripe--com-022--28102026).

**TRN-039 · 28/10/2026 · continuidad del chat al volver:** Javier confirma
mantener la conversación cerrada tal como aparece en consulta y corregir que la
reactivación oculte los mensajes anteriores. La consulta de la etapa activa reúne
sus mensajes y los de las etapas terminadas de la misma pareja preparador/alumno.
La etapa cerrada conserva su historial propio y no admite nuevos envíos. No se
trasladan mensajes ni se reabren vínculos antiguos: las respuestas se guardan en
la etapa activa y se mantienen acuses, permisos, MFA y paginación. Ningún otro
preparador/alumno comparte ese agregado. Cambio compatible en servidor, sin
nueva APK ni modificación de la vista inactiva.
[Contrato y verificación](TRAINER_MESSAGES_2026_10_27.md#continuidad-al-reactivar--trn-039--28102026).

**Distribución móvil · 28/10/2026 · frecuencia de APK:** Javier acepta la
beta.2 ya preparada y pide no generar APK por cada ajuste. Las siguientes se
prepararán para actualizaciones importantes o petición expresa; las pruebas
manuales habituales las realiza él en iPhone y Android. Se conservan las
verificaciones automáticas correspondientes al cambio. Este acuerdo no declara
aceptadas físicamente las push profesionales ni activa Apple/APNs.
[Distribución](ANDROID_BETA.md).

**TRN-038 · 28/10/2026 · invitación compartible por enlace:** Javier confirma
implementar el recorrido completo sin generar otra APK. Trainer solicita el correo
del alumno y prepara un enlace HTTPS para copiar, WhatsApp o correo; el envío lo
confirma el preparador en su canal. La página pública ofrece abrir la beta y un
código de respaldo. La app conserva la intención en memoria durante el acceso,
muestra al preparador y exige aceptación explícita. Nuevas invitaciones vinculadas
en servidor al correo confirmado de Auth; no sirven desde otra cuenta aunque se
reenvíe el código. Las antiguas conservan su contrato. Se mantienen hash, siete
días, cancelación, uso único, cupo, dos preparadores y consentimiento separado de
calendario. No hay redirecciones a tiendas inexistentes ni apertura HTTPS
verificada; tras instalar o cerrar el proceso debe reabrirse el enlace. Recepción
nativa requiere actualizar la app; la aceptación física queda pendiente.
[Contrato y pruebas](TRAINER_ACCESS_2026_10_20.md#invitacion-por-enlace--trn-038--28102026).

**TRN-037 · 28/10/2026 · push agrupadas para el preparador:** implementación
validada en código y contratos SQL; servidor Dev publicado con worker v9. Javier pide
avisos por mensajes de alumnos y vídeos de técnica compartidos. Se reutilizan
instalación, FCM, programador y cola con generación; consentimiento profesional
independiente del personal, apagado por defecto, con categorías editables.
Agrupa todos los alumnos por tipo/dispositivo: un minuto desde el último evento,
tope de dos desde el primero y al menos diez entre envíos del mismo tipo.
Respeta descanso y revalida lectura, compartición, acceso y vínculo antes del
envío. Abrir resuelve un recurso propio en servidor y mantiene MFA profesional.
No hay backfill ni push por Para mí. El 29/10 se acredita recepción física en
Samsung: tres mensajes producen un aviso y un vídeo otro. Se corrige la carrera
entre abrir el aviso y refrescar la instalación al reanudar: solo el cambio de
identidad invalida la ruta pendiente, incluido salir y reentrar con la misma cuenta.
Análisis y 1.446 pruebas raíz correctas. La beta.3 se instala sin desinstalar y
se aceptan físicamente conversación, vídeo con arranque sin proceso y supresión
tras lectura web. Apple/APNs mantiene su aceptación independiente pendiente.
[Contrato, límites y pruebas](TRAINER_PUSH_NOTIFICATIONS_2026_10_24.md).

**COM-021 · 28/10/2026 · anual general y propuesta militar:** Javier confirma
**39,99 €/año**, conservando **3,99 €/mes**, para el mismo Pro. Sustituye la
referencia anual de COM-004 y la propuesta sin aprobar de COST-005: ahorro
7,89 € frente a doce mensualidades (47,88 €), equivalente aproximado 3,33 €/mes.
Se actualiza la presentación; el precio localizado del proveedor sigue siendo
la autoridad al comprar. El catálogo Test Store EUR se actualiza y relee el
28/10: anual 39.990.000 microunidades y mensual 3.990.000. El CLI conserva sesión en el perfil
`entrenaop-dev`; el fallo anterior correspondía al perfil por defecto.
No se cambian compras existentes ni se habilitan ventas. **34,95 € para militares
sigue como propuesta**, pendiente de beneficiarios, acreditación, vigencia,
renovación y canal comercial; no se recoge documentación ni se concede por una
casilla editable. Javier confirma que hay que plantearlo bien antes de activar.
[Producto](PRODUCT.md#criterio-de-precio-inicial--com-004--10102026),
[comercialización](TRAINER_COMMERCIAL_CONTRACT.md).

**TRN-036 · 28/10/2026 · consulta profesional móvil:** implementada en código
y servidor Dev; instalación y aceptación física pendientes. Javier aprueba que
la app del deportista tenga dos espacios para cuentas profesionales: navegación
personal conservada y Resumen/Agenda/Alumnos/Mensajes para consulta. El selector
depende del acceso propio confirmado; las lecturas profesionales exigen MFA y
conservan la autorización de cada recurso. Reutiliza contratos, conversación y
lector de resultados compartidos; los creadores completos permanecen en web.
Bandeja técnica paginada sin URL, calendario compartido en lectura y reintentos
de revisión/corrección con operación fija. Sin nuevos cobros, algoritmo
profesional, push nativa al preparador ni cambios en producción.
[Arquitectura, pruebas y recorrido pendiente](TRAINER_MOBILE_WORKSPACE.md).

**Propuesta comercial · 28/10/2026 · cupo, algoritmo y Pro incluido:** Javier
plantea niveles de gestión profesional, algoritmo para preparador/alumnos con
Pro propio, y Pro incluido para alumnos. Se registra para evaluación, sin
aprobar precios, planes, derechos ni activación del algoritmo profesional.
Se conserva el acceso a las pautas sin compra obligatoria de Pro y la separación
de derechos personales/profesionales. Revisión del algoritmo, concesiones por
origen, vigencia y coexistencia con compras personales requieren concreción.
[Propuesta y límites](TRAINER_COMMERCIAL_CONTRACT.md#posibles-niveles-comerciales--propuesta-del-28102026).

**INT-022 · 28/10/2026 · acceso común a dispositivos y conexiones:** Javier
aprueba agrupar Salud y Garmin en Perfil → Dispositivos y conexiones. Se añade
`/profile/connections` y se conservan las rutas existentes de historial,
autorización Garmin y app del reloj. La pantalla consulta disponibilidad y
estado, sin pedir permisos de Salud ni iniciar conexiones. Los estados se
actualizan al volver de gestionar cada integración; un error no se presenta
como desconexión ni oculta las otras opciones. La gestión y retirada de acceso
siguen disponibles aunque no exista derecho comercial de sincronización.
Las futuras marcas se incorporarán cuando tengan un recorrido implementado;
no se anuncian como disponibles por aparecer en el objetivo de producto.
[Recorrido y límites](DEVICE_INTEGRATIONS.md#dispositivos-y-conexiones--int-022).

**INT-021 · 27/10/2026 · reconocimiento y descarga automática CIQ:** Javier pide
resolver la copia importada en fondo y continuar hasta automatizar la beta.
Se prepara 1.6: buscar primero biblioteca propia y, solo para un alias EOP exacto
previamente solicitado o registrado por el ensayo 1.5, biblioteca general. Una
coincidencia ambigua no autoriza apertura; encontrarla no atribuye propiedad ni
permite borrarla. Cada apertura conserva el manifiesto vigente del servidor.
Tras la primera lista completa autorizada se activa descarga automática cada
15 minutos, desactivable desde el menú; una desactivación guardada se respeta.
Un FIT por evento, diario de revisiones actuales, tres intentos como máximo y
treinta minutos de margen entre reintentos. Sin avisos ni intents automáticos.
HTTP 200 significa recibido, no comprobado; callbacks perdidos no bloquean todos
los eventos ni generan reintentos ilimitados. Revocación/denegación detiene el
modo automático. Implementación y pruebas preparadas; reconocimiento real y
actualización automática continuada pendientes de aceptación física en 1.6.
Garmin conserva el archivo 1.6.0 y firma verificados después de guardar la ficha,
pero la página de descarga todavía indica 1.5.0. Orden de instalación aceptada
para el mismo fēnix, sin ampliar permisos. Confirmar versión real en el reloj
antes de modificar la muestra o atribuirle resultados a 1.6.
Javier confirma **Beta 1.6, una sesión y ya estoy en la esfera**. Instalación y
lista inicial aceptadas; falta otra revisión automática. Trainer exige iniciar
sesión de nuevo antes de cambiar la muestra; no se aplica todavía ese cambio.
Tras entrar de nuevo en Trainer se aplica a la misma cita **Prueba Garmin ·
Automática 1**, con press banca 3×5 a 20 kg y descansos de 0:30, a las 22:41:38
UTC. App cerrada desde la confirmación de 1.6; el PC no solicita manifiesto ni
FIT. La primera lectura posterior conserva exportación 144 y última consulta
anterior al cambio. Se espera el ciclo automático antes de verificar el reloj.
El ciclo crea la exportación 155 a las 22:50:06 UTC y la traza propia confirma
un GET FIT 200 a las 22:50:07, sin petición de FIT/manifiesto desde el PC.
Se pide revisar primero EOP1000000155 en Fuerza: importación y reconocimiento
de esta descarga automática siguen pendientes; HTTP 200 no los acredita.
Javier confirma la revisión 155 y su receta correctas en Fuerza antes de abrir
EntrenaOP: importación automática aceptada. Falta comprobar reconocimiento sin
otra descarga desde la app y otra revisión sucesiva.
Al abrir no encuentra el campo Biblioteca del diagnóstico. Los logs propios
hasta 22:55:27 UTC no muestran otro GET del FIT 155 tras la consulta del reloj
de 22:52:59. Se pide confirmar lista/estado; campo y apertura aún pendientes.
Javier confirma una sesión lista y apertura de Automática 1 en Fuerza con datos
correctos; logs hasta 23:03:32 UTC conservan solo el GET de fondo de 22:50:07.
Primer ciclo completo aceptado sin redescarga al abrir. Diagnóstico aún pendiente
de corrección y segundo cambio sin aplicar; Javier necesita descansar. No se
publica otra versión ni se modifica la muestra durante este cierre.
[Contrato y prueba](DEVICE_GARMIN_TRAINING.md#reconocimiento-y-descarga-automatica--int-021).

**Beta Android · 27/10/2026 · distribución privada acordada:** Javier encarga
preparar y entregar una APK del deportista con firma estable, notificaciones y
entorno Dev. Se conserva el identificador Android, se separa el material privado
de Git y se fija la huella pública para las actualizaciones. Las copias debug
anteriores no admiten actualización directa con esta firma. Confirma que su
compañero usa fēnix 7 Solar: se prioriza el circuito existente por Garmin Connect
y se distingue del soporte/distribución Connect IQ todavía limitado al fēnix 8.
No se concede Pro, no se modifica producción ni se publica en las tiendas.
Javier concreta después que el compañero usará principalmente carrera y pide
mantener esta entrega y un recorrido sencillo, por su poca soltura informática.
No se amplía ahora Connect IQ ni el trabajo de fuerza para este piloto.
[Compilación, instalación y límites](ANDROID_BETA.md).

**INT-020 · 27/10/2026 · ensayo FIT silencioso en segundo plano:** Javier pide
probar una descarga sin abrir la app ni aceptar avisos. Se añade a Beta 1.5 un
modo experimental explícito y acotado a la única cita compatible del reloj.
Al armarlo captura todos los nombres de la biblioteca propia y la revisión
actual. Con la app cerrada consulta el manifiesto vigente y solicita un solo
FIT nuevo de esa cita, conservando permiso/revisión comprobados en cada petición.
Consulta cada cinco minutos mientras espera cambio, con ventana de treinta
minutos y sin avisos, borrado ni intents. Al elegir la revisión deja de programar
consultas. Durante el ensayo la app solo permite leer resultado o terminar:
abrirla no descarga ni consulta la red, para no falsear la prueba. HTTP 200 no
acredita importación; solo una copia propia nueva verificada localmente después
puede acreditarla. Se conservan preferencias y credencial; terminar restaura el
modo habitual. Compilación estricta y 38 pruebas por variante correctas. El aviso
de privacidad se actualiza y despliega solo en Dev; nueve pruebas HTTP, contrato
SQL con ROLLBACK y bytes publicados correctos.
Publicada en la misma ficha privada como 1.5.0 (Internal: 4), con firma verificada
y actualización encolada para el fēnix de 47 mm. Javier confirma después armado
y app cerrada. Se aplica la revisión de la misma muestra a las 23:10 peninsulares;
Dev acredita título nuevo, pendiente y sin ejecución, con última consulta del
reloj todavía anterior al cambio. Se espera el ciclo de fondo; importación física
aún no acreditada.
El ciclo crea después la exportación 144 y la traza propia confirma GET FIT 200
a las 23:13:28, con EntrenaOP cerrada según Javier. Se pide verificar primero la
copia nueva en Fuerza nativa. Javier confirma después que **EOP1000000144 aparece
y los datos son correctos**, sin haber abierto EntrenaOP: press banca 3×5 a 20 kg,
descansos de 1:15. Queda aceptada la descarga e importación silenciosa de esta
revisión en su fēnix 8 de 47 mm. Después confirma **una sola sesión** al terminar
el ensayo y volver a la lista habitual; no se habilita sincronización silenciosa
general.
Al volver a EntrenaOP, la foto y una nueva pulsación START conservan **FIT
solicitado en fondo**, sin pasar a instalada. La búsqueda por nombre en
`getAppWorkouts()` no confirma la copia propia y no hay respuesta FIT final
reflejada en pantalla. La importación visible en Fuerza no acredita todavía
propiedad/gestión desde nuestra app; causa pendiente de diagnóstico. Se pide
terminar el ensayo y Javier confirma el retorno con una sola sesión. Esto no
resuelve la confirmación de propiedad de la copia de fondo: el modo habitual
puede descargar de nuevo. Antes de generalizar se debe resolver esa confirmación.
[Protocolo](DEVICE_GARMIN_TRAINING.md#ensayo-silencioso-en-segundo-plano--int-020).

**Piloto Trainer · 27/10/2026 · alta asistida y app del deportista:** Javier
confirma que su compañero ya tiene una cuenta de entrenador activa y acceso al
portal, tras completar los pasos manualmente durante una videollamada. Pide
revisar la eficiencia de ese alta y valorar una APK funcional y avanzada para
probar la app del deportista. Se registra la necesidad; no se acuerda todavía un
nuevo flujo de alta ni se acredita una APK entregada o aceptada por el compañero.
[Observación y alcance](TRAINER_UX_NOTES_2026_10_22.md#alta-asistida-de-un-entrenador--27102026).

**INT-019 · 27/10/2026 · apertura de Fuerza en Beta 1.4:** Javier solicita
corregir el salto por la pantalla principal y los fallos de apertura, y actualizar
la misma beta privada. La lista se sustituye por una vista de apertura antes de
consultar el permiso. Un flujo por pantalla admite una única consulta y un único
intento nativo; salir cancela el temporizador y descarta respuestas tardías.
Se conserva la revalidación obligatoria de permiso, sesión y revisión en servidor.
Los errores nativos se distinguen de la actualización y conservan etapa/mensaje
locales en MENU → Estado de apertura; no se reintenta automáticamente ni se
invalida una descarga correcta por un fallo de intent. Beta 1.4.0 conserva UUID,
clave, permisos, credencial y ajustes de avisos. Compilación estricta, 25 pruebas
Monkey C en cada variante y firma IQ verificadas. Garmin confirma la actualización
privada 1.4.0 (Internal: 2), con firma Verified, y su instalación encolada para la
próxima sincronización del fēnix. Reapertura física en el fēnix aún
pendiente: la excepción original de 1.3 no quedó identificada y no se atribuye a
firmware. Desarrollo y distribución pública mantienen sus límites de INT-018.
[Contrato y validación](DEVICE_GARMIN_TRAINING.md#apertura-controlada--int-019--27102026).

**Continuación INT-019 · 1.4.1:** en la comprobación de 1.4 Javier comunica
«Acceso no confirmado / Sin respuesta válida -300» y texto recortado. El SDK
define -300 como timeout, anterior al intent nativo. Con Connect abierto y un
nuevo intento vuelve la sesión; Javier confirma después apertura y contenido
completos («sale todo»). No acredita todavía cancelación ni reapertura repetida.
Se publica 1.4.1 en la misma beta privada (Internal: 3): distingue transporte
de denegación, ofrece reintento manual con
pantalla/autorización nuevas y mide/parte líneas dentro del círculo. Se conserva
la comprobación de permisos; un timeout nunca autoriza la copia local. Treinta
pruebas por variante, firma IQ y pantalla de timeout en simulador correctas.
Garmin confirma instalación encolada al fēnix para la próxima sincronización.
Javier confirma **TODO EN ORDEN** a la comprobación de Beta 1.4.1, textos completos
y apertura de la sesión: instalación, presentación y apertura físicas aceptadas.
No se ha provocado otro timeout para ensayar el reintento manual ni repetido
cancelación/reapertura en esta versión.

**INT-018 · 27/10/2026 · distribución privada de Connect IQ:** Javier pide que
la primera distribución sea visible solo para nosotros. Se prepara **EntrenaOP
Beta 1.3.0**, con UUID propio y código compartido con Dev, manteniendo servidor
exclusivamente de desarrollo. La función Beta oficial de Garmin es visible solo
para la cuenta que sube la app; no permite compartir el enlace entre cuentas.
Compilación release y 16 pruebas por variante correctas. Javier autoriza crear el
nombre EntrenaOP, aceptar el acuerdo Garmin y enviar la beta privada. Ficha creada
con distintivo BETA, versión 1.3.0. Tras **Pending Scan**, avanza a **Pending** y
habilita Download. Javier autoriza las condiciones de descarga y Garmin confirma
la instalación en su fēnix 8 de 47 mm en la próxima sincronización. Javier confirma
después **Beta 1.3** abierta en el reloj con un código de vinculación nuevo: quedan
aceptados instalación e inicio desde Store. Después se confirma vinculación a la
cuenta secundaria de pruebas: su lista vacía inicial corresponde a que solo tenía
una carrera compatible con la vía normal. Se pauta desde Trainer una muestra de
fuerza 3×5 a 20 kg y descansos de 60 s, sin alterar esa carrera; manifiesto real
con ROLLBACK de una entrada y generador FIT correctos. Javier confirma después
una sesión y dosis/descansos correctos en Fuerza: descarga/apertura física desde
Beta Store aceptadas. Se retira su vínculo Beta para comprobar el bloqueo físico,
con rechazo de estado/manifiesto/descarga acreditado por servidor con ROLLBACK.
Javier confirma **Vinculación caducada o retirada** al reabrir Beta: revocación
física aceptada. El vínculo nuevo recupera la lista; una apertura local fallida
se recupera tras reiniciar el reloj y Javier confirma otra apertura sin reiniciar.
La excepción concreta queda sin identificar. Beta operativa y avisos activados
por Javier; no se rehabilita la credencial retirada. Próximo ajuste recomendado:
espera y diagnóstico claros al abrir Fuerza, conservando la comprobación de
permisos. Firma válida según el SDK: el texto de
error detectado antes estaba oculto en el formulario, con estado visible Verified.
Se publica aviso estático de privacidad exclusivamente en Dev; no concede acceso
a datos. 176 pruebas servidor, tipos estrictos y contrato SQL con ROLLBACK correctos.
Javier reafirma que la carrera sigue por el automático normal de Garmin; esta
app complementaria descarga FIT de fuerza y no sustituye aquella vía.
No se autoriza publicación pública ni producción.
[Ficha preparada y límites](../connect_iq/store/BETA.md).

**INT-017 · 26/10/2026 · cuenta y entrega privada Connect IQ aprobadas:** Javier
aprueba explícitamente implementar el diseño en Dev: código de ocho caracteres
válido diez minutos, revisión y confirmación desde la sesión de EntrenaOP,
credencial propia del reloj revocable de 90 días y máximo cinco relojes activos.
Solo sesiones propias compatibles de fuerza desde ayer hasta los próximos 14
días; comprobar permiso comercial, acceso a la fuente y revisión en servidor.
Reafirma que sin Pro ni servicio de entrenador activo no se puede vincular,
descargar ni sincronizar con Garmin. Conservar la gestión y revocación de
permisos no concede uso. Los FIT ya importados en la biblioteca nativa pueden
seguir disponibles fuera de EntrenaOP: no existe bloqueo remoto de esas copias.
Actualizar al abrir y mediante Actualizar; la consulta opcional cada 15 minutos
solo detecta cambios, está desactivada por defecto y no importa ni borra FIT.
Sin secretos administrativos o tokens Garmin en el reloj. Implementación Dev y
pruebas automáticas verificadas; vinculación real comprobada. El 27/10 Javier
confirma descarga privada y Fuerza nativa con dosis/descanso correctos tras ajustar
la identidad del FIT en servidor (`ciq-private-2`), sin reinstalar el PRG 1.0.
Retirada/revocación físicos y publicación siguen pendientes; cambio de receta
y repetición de actualización quedan aceptados más abajo.
Javier precisa después que hay que comprobar su aparición como entrenamiento de
hoy; abrir el FIT no acredita ese recorrido. Se retira la primera prueba y se
verifica una única cita activa el 27/10. Tras sincronizar, Javier confirma solo
«CIQ prueba 2» en Garmin Connect y en Entrenamientos del reloj. Esto acredita
calendario único y retirada de la anterior, sin acreditar aviso automático en Fuerza
ni asociar por ello el FIT propio a la entrada de Training API.
Javier pide comprobar actualización sin duplicados y automatizar el recorrido.
El ensayo conserva la misma cita y los mismos identificadores de calendario al
cambiar título y dosis a 3×6, 22,5 kg y 1:15. Confirma una sesión lista antes del
cambio. La 1.1 preparada
añade la OP oficial y avisos opcionales de cambios (apagados inicialmente): consulta
cada 15 minutos, un diálogo por huella nueva y descarga en primer plano al aceptar.
No se declara importación automática con la app cerrada ni limpieza de FIT antiguos.
Después Javier conecta el reloj y se copia/relee el PRG 1.1 con bytes y SHA-256
idénticos al compilado. Javier confirma después inicio en 1.1 y la OP naranja;
comunica el alias EOP dentro de Fuerza y confirma después las tres series de seis
repeticiones a 22,5 kg y descansos de 1:15. Queda aceptada la receta actualizada
en Fuerza nativa. Tras actualizar dos veces y reabrir, confirma una sola entrada
en la lista de EntrenaOP, sin errores. No acredita limpieza de la biblioteca
nativa. El siguiente ensayo es el aviso opcional de cambios con la app cerrada;
Javier confirma activación. Desde Trainer se cambia solo el título de la misma
cita a «CIQ prueba 2 - aviso automático»; Dev confirma revisión 5 y `sent` con
los mismos IDs Garmin, conservando dosis. La detección y aceptación del aviso
siguen pendientes; la prueba exige permanecer en la esfera con la app cerrada.
Javier confirma No molestar apagado y recepción de una notificación de Codex del
iPhone. Eso no acredita el diálogo propio. Dev registra respuestas 200; se prepara
1.2 con diagnóstico local acotado y quince pruebas Monkey C correctas para separar
consulta, respuesta e intento de aviso. No se identifica aún la causa ni se declara
corregido el aviso. Después se copia/relee 1.2 por USB con bytes y SHA-256 idénticos
al compilado. Javier confirma arranque, sincronización terminada y salida a la
esfera en 1.2. Se renombra la misma cita «CIQ prueba 2 - aviso 1.2», revisión 6,
dosis conservada y `sent` con los mismos IDs Garmin. Pendientes diálogo y
actualización al aceptar; si no llega, leer Último estado y HTTP tras la espera.
Javier comunica «Ya está actualizado» y 200 tras no ver aviso; ese estado describe
la última comprobación y no conserva el primer intento. Se prepara revisión 7 de
la misma cita, «CIQ prueba 2 - aviso final», y se acredita su consulta en Dev.
Javier comunica en ese primer resultado «App en primer plano», hace 2 min, HTTP
200, aunque había salido a la esfera. El filtro `AppBase.isActive()` suprime el
aviso en ese contexto y se retira como detector de primer plano. En 1.3 se sigue
BackgroundTimer del SDK: suspender el evento al abrir y programar cada 15 min al
salir, solo con consulta activada y vínculo válido sin código pendiente; la instancia
de fondo no reprograma al terminar. Compilación y dieciséis pruebas correctas;
PRG 1.3 copiado/releído por USB con hash idéntico al compilado. Javier confirma
inicio, sincronización y consulta/avisos activados antes de salir a la esfera.
Se prepara una revisión nueva (9) de «CIQ prueba 2 - aviso final», nombre y dosis
conservados; manifiesto completo de una entrada con identidad distinta de la
instalada y `sent` con los mismos IDs Garmin. Javier confirma aparición del aviso
con la app cerrada, aceptación, actualización sin errores y una sola sesión en la
lista de EntrenaOP. Queda aceptado físicamente ese ciclo en 1.3 el 27/10. Importación
en primer plano tras aceptar; sin garantía de inmediatez ni limpieza de la biblioteca
nativa. Revocación física y distribución Store siguen pendientes.
El 27/10 se retira el vínculo propio desde Perfil → Garmin. La interfaz confirma
«Acceso retirado»; SQL transaccional real con ROLLBACK comprueba `link_revoked`
para estado, manifiesto y descarga de la última exportación. No se extrae la
credencial. Pendiente la lectura del bloqueo en el reloj; no dar por aceptada
físicamente la revocación solo por estas comprobaciones de servidor.
[Contrato y límites](DEVICE_GARMIN_TRAINING.md#cuenta-y-entrega-privada--int-017--26102026).

**INT-016 · 26/10/2026 · puente Connect IQ, primero transporte y después cuenta:**
Javier autoriza la app complementaria y confirma físicamente el primer tramo
con EntrenaOP Dev 0.2: descarga sin USB, instalación propia, apertura en Fuerza,
títulos/notas, repeticiones, carga, isométrico de 0:07 y descansos 1:30/1:00.
Solo muestra sintética pública en Dev; generador `dc48764e` y OAuth existentes
conservados. Se corrige comparación de nombres, con 166 pruebas de servidor,
dos Monkey C y compilación estricta correctas. La respuesta llega después del
aviso de 60 s: la espera debe mejorarse y no acredita cancelación. El único
siguiente tramo es vinculación segura y entrega privada autorizada, con caducidad,
revocación y control de revisiones/reintentos. Background, duplicados repetidos,
otros relojes y retorno por esta vía quedan sin acreditar; no se adopta como
requisito general para fuerza.
[Contrato, aceptación y límites](DEVICE_GARMIN_TRAINING.md#puente-connect-iq--int-016--26102026).

**UI-066 · 26/10/2026 · acceso a la serie que se está registrando:** Javier
muestra en una grabación que debe buscar abajo la serie pendiente al abrir
«Series y registros». El panel abre situado en la última serie terminada con
datos por confirmar o, si no hay pendientes, en la serie actual. Conserva el
orden del entrenamiento y permite consultar otras series sin reposicionarse
con los ticks del descanso o al confirmar. Durante el descanso, «Completar datos
de la serie» abre directamente el editor de la última pendiente. El descanso y
la confirmación conservan sus contratos. Comprobación física de la nueva versión
pendiente.
[Comportamiento y validación](VISUAL_DESIGN.md#acceso-a-la-serie-pendiente--ui-066--26102026).

**INT-015 · 26/10/2026 · ejercicios privados de fuerza enviados a Garmin:**
Javier pide probar una sesión de su biblioteca profesional en su propio reloj.
Se amplía el envío de series convencionales a ejercicios públicos y privados
del autor de la plantilla pautada, conservando sus nombres, notas y dosis.
Las tres equivalencias de catálogo contrastadas se mantienen; sin equivalencia
se envía la instrucción sin afirmar categoría ni ejercicio de Garmin. No se
deducen equivalencias por nombre ni se modifica el catálogo oficial. Superseries
y demás formatos no traducidos siguen bloqueados. Dos códigos desconocidos no
justifican correspondencia automática al recibir resultados: revisión explícita.
Implementación y contratos verificados en Dev. El envío inalámbrico conserva
la receta, pero los títulos genéricos aparecen como «Ir» en el reloj. Javier
confirma después nombres propios y descansos correctos al cargar directamente
el FIT por USB en su fēnix 8. Se extrae un generador FIT reutilizable y probado;
no cambia entonces el transporte habitual. INT-016 acredita después el puente
Connect IQ con una muestra sintética y títulos propios, sin adoptar todavía
la app complementaria como requisito general ni confundir el puente FIT con
una corrección de Training API.
[Contrato y comprobaciones](DEVICE_GARMIN_TRAINING.md#ejercicios-privados-de-fuerza--int-015--26102026).

**TRN-033 · 26/10/2026 · «Para mí» y nombre editable:** Javier aprueba asignarse
sesiones/programas privados con su misma cuenta, sin plaza, y editar el nombre
desde Perfil. La vinculación interna propia se excluye del cupo comercial y del
máximo de preparadores externos; sin invitación ni conversación consigo mismo.
Reutiliza agenda, ejecución, resultados, versiones y protecciones. El nombre es
presentación validada, sin cambiar correo ni derechos. Implementado, aplicado y
validado en Dev; publicación web y distribución móvil se acreditan aparte.
[Contrato y evidencia](TRAINER_SELF_TRAINING.md).


**TRN-031 · ajuste del 25/10/2026 · borrar tras retirada confirmada de Garmin:**
Javier aclara que el recibo histórico no debe impedir quitar sesiones de prueba.
Se permite borrar la cita propia retirada sin ejecución/resultados cuando Garmin
tiene la retirada confirmada y no quedan operaciones pendientes ni leases vigentes. Se
conservan recibos/versiones, autoría, identidad eliminada y protección frente a
reaperturas concurrentes; el sincronizador excluye las citas borradas. La falta de
confirmación, incertidumbre, otros IDs remotos no cerrados y referencias deportivas
protegidas mantienen el bloqueo. Implementado/aplicado y publicado/verificado
en Trainer Dev; evidencia en el documento responsable.
[Contrato y evidencia](TRAINER_CLIENT_PLANNING.md#ajuste-retirada-de-garmin-confirmada--25102026).

**TRN-031 · 25/10/2026 · archivo y borrado protegido:** Javier confirma ambos
recorridos con filtros. Archivar solo cambia visibilidad propia del preparador;
el alumno y los demás conservan la retirada. Restaurar no reactiva la sesión.
Borrar exige cita propia retirada, MFA y ausencia de ejecución/resultados y otras
referencias protegidas. El criterio Garmin se ajusta después en la entrada anterior:
un recibo cerrado no bloquea por sí mismo. Se conserva plantilla e historial de avisos; no se generan push al
archivar/restaurar. Implementado y aplicado en Dev con recibos idempotentes y
protección de enlaces externos concurrentes. Trainer Dev publicado/verificado;
aceptación humana pendiente. [Contrato y evidencia](TRAINER_CLIENT_PLANNING.md#archivo-y-borrado-de-asignaciones--25102026).

**TRN-029 · 25/10/2026 · avisos agrupados y recordatorios opcionales:**
Javier aprueba agrupar planificación y conversación y elegir recordatorio el
mismo día o el anterior. La bandeja agrupa por alumno, preparador y tipo sin
borrar eventos. Leer un grupo solo acusa la generación mostrada. El servidor
agrupa las push, limita su repetición, respeta descanso/zona IANA y revalida
lecturas, vínculo y sesiones antes del envío. Recordatorios apagados por defecto;
uno por alumno/día de entrenamiento en cada dispositivo, incluso con varios
preparadores. Hora y descanso editables; no activa permisos del teléfono.
Implementado y aplicado en Dev; recepción física de estos nuevos recorridos
pendiente. Apple/APNs y contador nativo siguen fuera de este tramo.
[Política y evidencia](TRAINER_PUSH_NOTIFICATIONS_2026_10_24.md#agrupación-y-recordatorios--25102026).

**Garmin · ciclo de entrega visible y prioridad · 25/10/2026:** Javier pide
pulir primero Garmin y pospone otras marcas. Se mantienen receta independiente,
consentimiento por cuenta y cierre explícito de resultados. Deportista y Trainer
consultan estados plegables de sus citas: pendiente, enviada, cambios/retirada
pendientes, retirada confirmada y resultados incorporados. El preparador no ve
entregas de otra relación por compartir calendario. Los recibos fallidos conservan
su causa y mover fecha exige confirmar el calendario, además del ACK del proveedor.
Implementación y contratos comprobados solo en Dev. Javier acepta alta automática,
cambio de día y retirada en fēnix; Trainer Dev publicado/verificado desde a4bfb355.
La confirmación de resultados sigue siendo explícita. Aceptación física nueva del
algoritmo y de sus resultados pendiente, sin extender el alcance a otras marcas.
[Contrato y evidencia](DEVICE_GARMIN_AUTOMATIC_SYNC.md#revisión-del-ciclo-completo--25102026).

**TRN-029 · 25/10/2026 · Firebase separado y ensayo Android:** Javier autoriza
crear `EntrenaOP Dev` (`entrenaop-dev`), en Spark, independiente de sus proyectos
anteriores, y conectar una cuenta técnica de Cloud Messaging a Supabase Dev.
Dev identifica datos/configuración de pruebas; el código construido es el mismo
producto que se publicará con configuración de producción separada. No se
rehacen los creadores ni se convierte el entorno de pruebas en producción.
Android ya se usaba para las pruebas y el iPhone 12 es su teléfono habitual.
Se conserva la elección por cuenta y el permiso del dispositivo. El programador
reutiliza el patrón de Garmin de capacidades de un uso y corta duración: mantiene
JWT de plataforma y no deja claves permanentes en la cola administrada de HTTP.
El envío manual conserva su credencial estable y secreto adicional; la clave
interna de Supabase se reserva a las consultas del worker.
[Configuración y evidencia](TRAINER_PUSH_NOTIFICATIONS_2026_10_24.md).

**TRN-029 · 25/10/2026 · activación y pagos de las tiendas:** Javier pospone
Apple Developer y los demás pagos de publicación mientras se pule la app;
diciembre de 2026 es una referencia orientativa, no una fecha de lanzamiento.
Se puede preparar y ensayar FCM en Android con Firebase Spark sin pagar Google
Play. Los avisos internos, las alertas remotas y el indicador del icono son
comportamientos separados: integrar FCM no acredita sincronización de badges.
No se activa una suscripción o facturación por esta conversación.
[Estado, requisitos y coste](TRAINER_PUSH_NOTIFICATIONS_2026_10_24.md).


**TRN-032 · 25/10/2026 · publicación automática de Trainer Dev:** Javier pide
el mismo circuito automático que ADMIN, con validación, paquete y despliegue
separados. Ambos portales reutilizan el motor FTPS seguro y la activación
versionada, manteniendo adaptadores, identidad, cuenta confinada, secretos y
entorno propios. Trainer solo puede publicar en `trainer.entrenaop.es`, proyecto
Dev `sxbxfjqgoddzhtcyhalw`, desde `main`. La variable de repositorio
`TRAINER_DEV_DEPLOY_ENABLED` controla el envío; sin habilitarla se valida y
conserva el artefacto. No se reutiliza ni se amplía la cuenta ADMIN. La cuenta
Trainer y sus secretos se configuran con intervención de Javier para la
contraseña. Activación y primera transferencia verificadas por HTTPS el
25/10 en el run `40225422916`. No se modifica producción ni se añade limpieza
destructiva del servidor.
[Contrato, activación y pruebas](TRAINER_DEPLOYMENT_2026_10_25.md).

**TRN-034 · ampliación del 27/10/2026 · mensajes en cada alumno e iPhone:**
Javier confirma los avisos globales y pide globos en las tarjetas de alumnos y
conversaciones, con acceso al chat pendiente del alumno. Se reutiliza una sola
consulta del portal; el recuento por alumno incluye sus etapas anteriores y no
queda limitado por las 50 etapas de la bandeja. Pide además dejar preparadas las
fuentes móviles para probar el refresco y los cambios existentes en el iPhone;
la actualización del Mac y ejecución de Xcode las realiza Javier. No adelanta
los push de iOS ni los pagos aplazados de Apple.
[Contrato](TRAINER_MESSAGES_2026_10_27.md), [prueba en iPhone](IOS_DEVELOPMENT.md#probar-trainer-y-el-chat-actualizado--27102026).

**TRN-031/034 · 27/10/2026 · retirada en agenda y avisos del preparador:**
Javier pide retirar sesiones desde el calendario, un indicador de mensajes de
alumnos y refresco periódico de conversaciones. Se reutiliza la cancelación
protegida; el resumen profesional tiene recibos privados por mensaje y MFA,
contador global y acceso a la etapa exacta. Solo abrir/cargar una conversación
visible acredita sus mensajes recibidos; no los envíos concurrentes. Consulta
de avisos cada 30 segundos y conversación cada 15, pausadas en segundo plano;
no incorpora push web ni modifica los avisos del alumno. [Contrato y evidencia](TRAINER_MESSAGES_2026_10_27.md).

**TRN-030/031 · corrección del 27/10/2026 · clic y arrastre por entrada:**
Javier pide que el calendario responda al ratón sin mantener pulsado. Se reproduce
que una ventana compacta imponía pulsación larga por usar el ancho para decidir
el gesto. Ratón/trackpad pasan a arrastre al mover y dedo/lápiz conservan pulsación
larga, independientemente del diseño. Las tiras movibles muestran agarre y asa;
se conservan clic de detalle, cancelación, revisión y protecciones existentes.
[Regresión y verificación](TRAINER_DESKTOP_2026_10_25.md#arrastre-por-dispositivo-de-entrada--corrección-del-27102026).

**TRN-030/031 · 27/10/2026 · agenda mensual con eventos legibles:** Javier
pide una agenda tipo Google/iOS Calendar: tiras con alumno y sesión, color estable
por alumno, detalle al pulsar y arrastre entre fechas mediante la revisión
existente. Dos entradas por celda y lista «+N más»; estados también por icono y
texto. Se conservan filtros, paginación y protecciones de ejecución/servidor. No
se añaden horas ficticias ni calendarios externos. La confirmación de programas
conserva el programa elegido sin consultar de nuevo el catálogo y fija sus
acciones al pie. La app del deportista y los avisos mantienen su recorrido aparte.
[Presentación y verificación](TRAINER_DESKTOP_2026_10_25.md#agenda-mensual-con-eventos--27102026).

**TRN-031 · ajuste del 26/10/2026 · asignación sin catálogo redundante:**
Javier muestra que una sesión arrastrada al calendario vuelve a desplegar toda
la biblioteca después de elegir alumno. La confirmación conserva la sesión y
fecha recibidas; muestra nombre, versión e indicaciones y carga el catálogo solo
al pulsar «Cambiar sesión». El botón de asignar queda en el pie fijo. Los flujos
sin sesión elegida conservan el selector; elegir no confirma la pauta. Se
mantienen el vínculo, permisos y reintento con el mismo UUID de operación.
[Recorrido y validación](TRAINER_CLIENT_PLANNING.md#confirmación-de-una-sesión-ya-elegida--26102026).

**TRN-031 · 25/10/2026 · planificación desde la ficha del alumno:** Javier
aprueba implementar biblioteca, calendario conjunto, detalle y objetivos de
oposición desde la ficha. Se reutilizan los creadores, pautas, resultados y
consentimiento existentes. Crear vuelve al alumno y día seleccionados, sin
confirmar una asignación automáticamente. Tus pautas se pueden adaptar/mover;
las ajenas conservan solo lectura. Los objetivos pertenecen al servicio de cada
pareja preparador/alumno: título, fecha opcional y metas por protocolo, sin leer
su preparación personal ni abrir resultados del otro profesional. Última y
anterior evaluación comparable se distinguen del mejor registro consultado y
no calculan puntos oficiales. La agenda propia se consulta por alumno/periodo,
con paginación explícita; retirar el consentimiento elimina la vista ajena.
[Contrato y verificación](TRAINER_CLIENT_PLANNING.md).


**Garmin · acceso visible al automático · 25/10/2026:** Javier señala que el
envío automático resulta difícil de encontrar dentro de «Enviar una sesión».
La conexión del deportista muestra directamente el interruptor y su estado,
con alcance, cambios/cancelaciones y explicación plegable del recorrido. El
envío manual queda como acción secundaria identificada. Ambas pantallas usan
el mismo control y puerto existente; abrirlas no concede consentimiento ni
modifica la preferencia. Se conservan derechos, permisos y comprobaciones de
servidor. [Presentación y validación](DEVICE_GARMIN_AUTOMATIC_SYNC.md#acceso-visible-al-automático--25102026).

**TRN-030 · prioridad profesional aclarada · 25/10/2026:** Javier descarta
priorizar sueño, VFC y Body Battery para este pulido. El interés está en facilitar
planificación por alumno, coordinación semanal de fuerza/carrera y objetivos de
oposición. El recorrido queda después aprobado y desarrollado en TRN-031. [Contexto](audits/harbiz-2026-10-21.md#revisión-final-del-25102026).

**TRN-030 · contraste final con Harbiz/Garmin · 25/10/2026:** Javier pide
aprovechar las sesiones abiertas antes del fin de la prueba y pulir Trainer.
Las comprobaciones en servicios externos usarán perfiles existentes y nombres
normales de entrenamiento cuando haga falta redactar contenido, evitando
etiquetas de auditoría o de EntrenaOP. Esto no autoriza invitaciones, mensajes,
compras ni compartir datos. El pulido inmediato reúne las fechas de una pauta y
permite desplazar su inicio conservando días civiles; presenta resultados del
reloj sin perder decimales ni confundir temporizador con tiempo transcurrido.
No se amplían los datos compartidos ni las API aprobadas por mostrar métricas
visibles en Garmin Connect. [Contraste y prioridades](audits/harbiz-2026-10-21.md#revisión-final-del-25102026).


**TRN-030 · cierre visual de creadores y pantallas · 25/10/2026:** Javier pide
terminar la revisión de todas las pantallas actuales de Trainer y ADMIN, con
prioridad en los creadores compartidos. En escritorio, fuerza y carrera editan
las propiedades de la selección en un panel lateral; guardar queda fijo al pie.
Programas muestra fases y recetas resumidas, desplegables al trabajar sobre ellas;
la validación debe revelar un campo obligatorio aunque su fase esté plegada.
El creador de ejercicios presenta medios y ficha en dos columnas. La composición
se adapta al ancho y conserva datos, versiones, borradores y alternativas al
arrastre. No supone activar cobros/push ni cerrar funciones futuras de los 16
puntos. [Matriz de pantallas y evidencia](TRAINER_DESKTOP_2026_10_25.md).


**TRN-030 · precisión visual del 25/10/2026:** Javier confirma que el acabado
del portal debe acercarse a la preview aprobada, además de compartir su
estructura. Tema de escritorio acotado a los portales: superficies planas,
tipografía y controles más ligeros, navegación agrupada, pestañas con indicador
y paneles mejor proporcionados. No se cambia la presentación del deportista
ni se añaden funciones o datos ficticios del prototipo.

**TRN-030 · 25/10/2026 · escritorio y arrastre profesional:** Javier aprueba
implementar el recorrido completo de la propuesta en Trainer y ADMIN, usando
componentes y creadores compartidos. Se organiza la interfaz por el espacio real
de la ventana, con biblioteca, composición, calendario y detalle en contexto.
Arrastrar dentro del creador modifica el borrador; sobre calendario prepara una
operación revisada, con los mismos controles y confirmaciones que los botones.
El contenido del otro preparador continúa en solo lectura y las carteras siguen
aisladas. No se sustituye Flutter ni se copian editores. Los ejemplos del
prototipo no autorizan nuevos cobros, permisos ni datos ficticios en el producto.
Firebase, pruebas push y Apple se dejan para después; los cobros reales siguen
pospuestos. Desarrollo individual, sin agentes ni coordinación con otros chats.
[Alcance, ejecución y evidencia](TRAINER_DESKTOP_2026_10_25.md).

**TRN-029 · 24/10/2026 · continuidad, etiquetas y push:** Javier encarga cerrar
la recuperación de sesiones hijas de programa y adaptaciones, añadir etiquetas
privadas de biblioteca y preparar notificaciones push. Cobros y la instalación
con Xcode quedan fuera. Se reutilizan editores y checkpoints comunes; recuperar
un formulario no publica ni aplica una pauta. Los enlaces al programa y la
revisión de la asignación se validan también en servidor. Las etiquetas son
organización privada por autor, separada de las categorías oficiales.
Javier confirma que todavía no dispone de Firebase/configuración Apple de push
y autoriza preparar la integración en Dev para activarla después. Firebase es
una opción de transporte, no un requisito de los avisos ni una sustitución de
Supabase. El envío no expondrá contenido privado ni concederá acceso al recurso.
La entrega preparada no se presentará como recepción push física acreditada.
También señala el desaprovechamiento de pantallas de escritorio: se registra
como revisión de composición y flujo, sin decidir una migración de framework.
[Continuidad](TRAINER_SESSION_WORK_DRAFTS.md), [avisos](TRAINER_STUDENT_NOTICES.md).

Avance del 24/10: recuperación contextual aplicada y verificada en Dev. El
selector compartido incorpora etiquetas privadas de ejercicios (ocho de hasta
32 caracteres por referencia, 5.000 referencias técnicas por autor/contexto),
con CAS/recibos, búsqueda y filtro. No modifica el contenido ni añade todavía
etiquetas a sesiones/programas completos. [Contrato](TRAINER_EDITOR_PREFERENCES.md).
El transporte push de FCM queda preparado, desactivado y aplicado en Dev;
no se acredita recepción con la app cerrada. Firebase sigue siendo una elección
de transporte; APNs directo es posible pero no se ha implementado ese adaptador.
La activación exige configuración del proveedor, Apple y aceptación física.
Firebase 13 exige Xcode 26.2/Swift 6.2.3; CI selecciona ese Xcode y el Mac
local debe disponer de esa versión o superior, aunque el transporte esté apagado.
[Contrato y evidencia](TRAINER_PUSH_NOTIFICATIONS_2026_10_24.md).

**TRN-028 · 24/10/2026 · varios preparadores y calendario autorizado:**
Javier confirma implementar la colaboración por alumno. El piloto admite dos
preparadores activos, cada uno con cupo e historial independientes. El alumno
activa o revoca explícitamente la lectura de su agenda y pautas para coordinar
fuerza y carrera. No comparte carteras, bibliotecas privadas, resultados,
conversaciones ni notas internas; cada preparador edita únicamente sus pautas.
El último vínculo finalizado desactiva la compartición. La app identifica
autores y conversaciones y conserva avisos e historial.
[Contrato, verificación y límites](TRAINER_MULTI_COACH_2026_10_24.md).
Sustituye la exclusividad anterior y concreta TRN-026/027; grupos, pagos
conjuntos y edición cruzada quedan fuera. También se corrige el arrastre
flotante con coordenadas absolutas, sin reconstruir la calculadora por evento.

**TRN-027 · 24/10/2026 · colaboración por alumno y herramientas flotantes:**
Javier precisa TRN-026: compartir una preparación se limita al alumno concreto.
Sus preparadores deben poder consultar la planificación compartida de ese alumno
para coordinar fuerza y carrera, sin acceso a las respectivas carteras de clientes.
No exige una organización o equipo global; consentimiento, permisos de detalle,
edición cruzada y comunicación quedan por concretar antes del cambio de servidor.
Los grupos negociados en otro chat quedan fuera de este trabajo. Se registra el
criterio futuro; el contrato implementado continúa admitiendo un único preparador.
[Criterio de colaboración](TRAINER_UX_NOTES_2026_10_22.md#precisión-del-24102026-colaboración-limitada-al-alumno).
Pide además reutilizar la calculadora de ritmos en Trainer y ADMIN desde
Herramientas, en una ventana desplazable que permita seguir usando el editor.
El cálculo pasa a `workout_core`, la interfaz a `workout_editor_ui` y el contenedor
flotante genérico a `entrena_ui`, sin dependencias nuevas ni cambios de reglas.
[Alcance y verificación](PROFESSIONAL_TOOLS_2026_10_24.md).
El 24/10 Javier autoriza retomar la coordinación con el otro chat para publicar
esta entrega Dev. Tras reiniciar el entorno, Trainer publica las fuentes
`793adbf8`, que incluyen la calculadora de `07c35746`; HTTPS y la interfaz real
acreditan cálculo, desplazamiento y conservación de valores al minimizar.
TRN-028 implementa posteriormente la colaboración con consentimiento del alumno.

**Revisión y comparación de resultados · 24/10/2026:** filtro opcional
«Solo diferencias con la pauta», desactivado al entrar, y comparación por fecha
para deportista y Trainer dentro de sus permisos actuales. Reutiliza el dominio
puro de `workout_core` y los controles de `workout_editor_ui`, con adaptadores
sobre los repositorios existentes. La comparación inicial exige la misma
plantilla y versión; empareja bloque, posición, variante y serie, nunca nombres.
La carga es bajo demanda y paginada. Conserva valores ausentes, tiempos nativos,
omisiones, RIR y cambios de pauta/contexto, sin nota automática de rendimiento.
AMRAP compara vueltas y parciales; su receta no se transforma en series.
[Alcance y verificación](TRAINER_PRIVATE_WORKOUTS.md#revisión-y-comparación--24102026).

**Métricas registradas y plegado del informe · 24/10/2026:** Javier pide
ocultar las métricas sin observaciones (por ejemplo, distancia en banca o RPE
sin declarar) y reducir el informe general del alumno a tarjetas de ejercicio
y AMRAP plegadas al entrar. Se conservan ceros reales, ausencias parciales y
los resultados guardados. El comparador común también oculta el esfuerzo global
si no está declarado y las medidas ausentes en ambas sesiones; si solo falta
una fecha, conserva esa ausencia junto a la medición disponible.
[Presentación del informe](TRAINER_PRIVATE_WORKOUTS.md#informe-general-compacto--24102026).

**Publicación Dev sin confirmaciones repetidas · 24/10/2026:** Javier indica
que los cambios terminados y validados se suban y publiquen directamente.
La autorización continua de commit y push en main se amplía a los despliegues
y publicaciones necesarios en los entornos Dev del proyecto. No se vuelve a
pedir permiso por cada paquete; se conserva la validación, la comprobación de
destino y la verificación del resultado publicado. Producción y reescritura
de historial conservan sus límites anteriores. Regla operativa responsable:
[AGENTS.md](../AGENTS.md#reglas-del-repositorio).

**UI-065 · 23/10/2026 · resultados profesionales compactos:** Javier pide
agrupar las series de fuerza del mismo ejercicio en una tarjeta plegable,
con resumen, colores por formato y detalle claro, evitando una tarjeta por
serie. Se conserva la separación por bloque y posición de ejercicio: repetir
un nombre no autoriza mezclar sus resultados. El resumen no promedia valores
distintos ni copia objetivos como mediciones; cada excepción, omisión, tiempo
original y marca sigue disponible al desplegar. Los tramos de carrera y la
receta AMRAP conservan su semántica. Es presentación de Trainer, sin cambios
en resultados, permisos, contrato de recepción o creador compartido.
Versión `3c7ff9a1` publicada con autorización expresa en Trainer Dev y contrastada
por HTTPS y Chrome sobre el resultado existente, sin alterar sus marcas.
[Agrupación y verificación](TRAINER_PRIVATE_WORKOUTS.md#resultados-compactos--ui-065--23102026).
El 24/10 Javier pide aplicar el mismo criterio al historial del deportista.
Se amplía la presentación local con tarjetas de fuerza plegables, colores por
formato, resumen de series completadas/omitidas/pendientes y control conjunto
«Desplegar todo / Plegar todo». Conserva identidad de bloque y posición,
correcciones por serie, datos originales, AMRAP agregado y tramos de carrera.
No modifica el cierre, la recepción, los permisos ni las mediciones guardadas.

**INT-014 · 23/10/2026 · tiempos legibles y comparación explicada:** Javier
pide minutos y segundos en lugar de totales de segundos en objetivos y resultados.
El detalle y sus totales usan reloj `m:ss`, como el resultado profesional existente.
«Diferencias con la pauta» sustituye al rótulo tajante anterior y explica los
tramos afectados, manteniendo los criterios de comparación y los datos originales.
No es una nota deportiva ni la puntuación de Garmin. Cada serie de dispositivo
conserva además tiempo nativo numérico para calcular el ritmo sin cuantizarlo;
una corrección manual descarta esa precisión heredada. Se enriquece el historial
solo desde evidencia original y marcas de dispositivo coincidentes. El envío
de carrera sigue usando `RUNNING`,
sin un cambio verificado de perfil nativo de reloj.
[Comportamiento y límites](DEVICE_GARMIN_TRAINING.md#tiempos-comparación-y-perfil-del-reloj--int-014).

**INT-013 · 23/10/2026 · recorrido de fuerza con reloj:** Javier
pide que fuerza reutilice el creador común y tenga el recorrido de carrera:
asignación, envío, cambios/cancelaciones y retorno de mediciones para cerrar
la cita y alimentar el seguimiento. Autoriza después su implementación solo
en Dev. Primera entrega: series convencionales profesionales con tres variantes
de catálogo contrastadas, envío/cambios/cancelaciones por la infraestructura
existente y retorno FIT de series, repeticiones y carga. Contratos SQL con
ROLLBACK y fixtures SDK verificados; primera creación/asignación desde Trainer
y envío real desde EntrenaOP aceptados por Garmin y confirmados en calendario.
Ensayo técnico posterior con fēnix 8 y actividad simulada: receta visible en
el reloj, retorno FIT recibido automáticamente, series revisadas y misma cita
completada desde la app, con resultado legible en Trainer. No acredita una
sesión física de fuerza realizada. La autoevaluación se conserva desde la
declaración visible en Garmin; no se inventa esfuerzo ni se cambia el cierre.
Otros formatos, ejercicios y prescripciones especializadas del algoritmo
permanecen incompatibles, sin degradación silenciosa. No se confunde la pauta
enviada con lo realizado ni se rellenan mediciones ausentes.
El cierre actual de carrera sigue requiriendo revisión y esfuerzo declarado;
esta petición no autoriza convertirlo en cierre automático.
[Alcance y primer recorrido recomendado](DEVICE_GARMIN_TRAINING.md#fuerza--recorrido-solicitado-int-013).

**INT-012 · 23/10/2026 · retorno de carrera y cierre de cita:** Javier pide
recibir la actividad de Garmin y completar su sesión con mediciones reales.
Se conserva evidencia por cuenta y se exige revisión explícita de cita/vueltas,
sin inferir parciales ni duplicar resultados. La confirmación atómica reutiliza
el cierre deportivo y la visibilidad profesional existentes. Esfuerzo declarado
y mediciones del reloj son hechos distintos; tiempo entrenado y confirmación
también. Implementación y servidor activos solo en Dev; retorno real confirmado
desde la app web con una única ejecución y semana completada. Auto Lap se agrupa
por evidencia nativa y una versión anterior archivada exige recibo exacto y
asignación vigente. La actualización del menú en iPhone sigue pendiente.
[Contrato, seguridad y verificación](DEVICE_GARMIN_ACTIVITY_RETURN.md).

**UI-061 · 23/10/2026 · fuerza con tarjetas por formato:** Javier solicita
extender al creador común de fuerza los colores, plegado y arrastre de carrera.
Cada bloque conserva su formato explícito, ejercicios, rondas y excepciones
por serie; color y nombre permiten identificarlo sin depender solo del color.
Se abre un bloque a la vez y se pueden mover bloques completos y ejercicios
dentro de su bloque. Se mantienen las acciones de subir/bajar. Es presentación
compartida entre deportista, ADMIN y Trainer: no añade otro contrato, modifica
permisos ni habilita el envío de fuerza a Garmin. Paquete `e2294d73` publicado
en Trainer Dev con autorización expresa y comprobado por HTTPS y Chrome.
ADMIN Dev también publicado y verificado; CI ADMIN y Garmin/iOS correctas.
[Alcance y verificación](WORKOUT_EDITOR_SHARED_2026_10_22.md#fuerza-compacta--ui-061).

**INT-009 · aceptación física parcial · 23/10/2026:** Javier completa una
carrera creada en Trainer y enviada al fēnix 8. Confirma funcionamiento de
pasos, recuperaciones, avance con Lap y avisos de ritmo. La revisión de solo
lectura en Dev confirma la entrega y su receta; Garmin registra las cinco
repeticiones previstas. La receta real tiene calentamiento manual y
enfriamiento por tiempo, por lo que no acredita enfriamiento hasta Lap ni
umbrales de alerta medidos por separado. Cambios/cancelaciones automáticos,
omisión de recuperación y nuevos objetivos necesitan sus pruebas específicas.
La actividad externa no confirma por sí sola el resultado en EntrenaOP.
[Evidencia y límites](DEVICE_GARMIN_TRAINING.md#carrera-física-completa--23102026).

**INT-011 · 22/10/2026 · creador de carrera compacto:** Javier pide reducir
el desplazamiento y editar la recuperación dentro de su serie mediante
selectores, sin la acción visible «Editar recuperación como paso». La interfaz
común muestra resúmenes plegables, un tramo abierto y repeticiones iguales
agrupadas con posibilidad de editar una repetición por separado. «Sin objetivo»
oculta y elimina los ritmos elegidos; «Ritmo» muestra sus límites independientes
para trabajo y recuperación. La omisión de la última recuperación se conserva.
Es una agrupación de presentación sobre los pasos planos V2 existentes: no
cambia contratos, permisos ni datos SQL. Pulso/cadencia/potencia continúan
pendientes de implementación completa.
El 23/10 Javier autoriza publicar el paquete validado en Trainer Dev y
reintentar solo la retención fallida de ADMIN; ambos terminan correctamente.
Javier confirma el 23/10 que quiere coger y arrastrar las tarjetas, además de
Subir/Bajar. Se añade un asa común con ratón y tacto; mueve toda la serie con
repeticiones/recuperaciones, conserva colores y solo modifica el orden al soltar.
Autoriza publicar la ampliación `f050b422` en Trainer Dev; publicada y verificada
junto a ADMIN, con CI Garmin/iOS y ADMIN correctas.
[Alcance y aceptación](WORKOUT_EDITOR_SHARED_2026_10_22.md#creador-de-carrera-compacto--int-011).

**INT-010 · 22/10/2026 · publicación automática de carrera en Garmin:** Javier
autoriza envío, cambios y cancelaciones del entrenador y del algoritmo, solo
en Dev y manteniendo Clean Architecture. Se añade una preferencia persistente
por cuenta/generación, conciliador y cola privados, reutilizando la entrega
común. La primera implementación usa catorce días y procesamiento periódico;
es una política Dev revisable. Desactivar no cancela, cancelar no borra
actividades realizadas y un resultado incierto no autoriza duplicar sesiones.
La prueba física del ciclo nuevo sigue pendiente.
[Contrato, operación y comprobaciones](DEVICE_GARMIN_AUTOMATIC_SYNC.md).

**INT-009 · 22/10/2026 · pasos de carrera independientes del proveedor:**
Javier confirma un modelo propio de EntrenaOP y adaptadores por fabricante,
con capacidades explícitas y sin perder pasos o alterar la pauta silenciosamente.
La definición separa tipo de paso, condición de finalización y objetivo.
El avance manual es un concepto del dominio; Lap es su presentación en Garmin.
La misma receta debe servir al creador de las tres apps y a su ejecución.
Primera vertical implementada: tipos de paso, tiempo/distancia/manual y
libre/ritmo en las tres apps, guardado compatible, ejecución y exportador Garmin.
Migraciones y servidor activos solo en Dev. Carrera física aceptada con los
límites anotados el 23/10; pulso/cadencia/potencia siguen pendientes.
[Implementación y verificación](RUNNING_STEPS_V2.md).
[Contrato y secuencia propuesta](WORKOUT_EDITOR_SHARED_2026_10_22.md#siguiente-contrato-de-carrera-int-009).

**INT-009 · ajuste de aceptación · 22/10/2026:** Javier confirma que la sesión
muestra calentamiento, series y recuperaciones, y prefiere «Tiempo» en los
selectores de carrera frente a «Duración». Se cambia la presentación común sin
alterar unidades ni datos guardados. Confirma dos necesidades para fartlek:
ritmo propio en el tramo suave y repetir combinaciones de varios pasos. El
trote asociado puede convertirse ahora en un paso editable con ritmo propio.
`Repetir grupo` expande una selección contigua en vueltas ordenadas, con
«Omitir última recuperación» desactivado por defecto. Javier solicita esta
opción explícita tras mostrar su fartlek de Garmin; la omisión elegida forma
parte de los pasos guardados, nunca de una adaptación silenciosa del exportador.
La secuencia expandida se conserva y edita por pasos; no incorpora grupos
jerárquicos persistentes ni repeticiones nativas del fabricante. El envío
manual actual es un ensayo controlado; la expectativa de producto es enviar
automáticamente las pautas autorizadas una vez vinculada la cuenta. Esa
automatización y su ciclo de revisión/cancelación siguen pendientes, no se
activan mediante este ajuste de interfaz.

**INT-008 · 22/10/2026 · creador único para deportista, ADMIN y Trainer:**
Javier autoriza corregir las tres apps mediante el mismo creador. Se sustituyen
los formularios propios del deportista por adaptadores a `workout_editor_ui`,
con catálogo, Pro y borradores por cuenta propios. ADMIN/Trainer conservan sus
bindings y permisos. Se corrigen autoguardado inicial de excepciones, herencia
accidental de carga/RIR y límite total de tramos. No cambia el contrato SQL de
carrera ni habilita fuerza en Garmin; fases y su persistencia son el siguiente
bloque. [Alcance y comprobaciones](WORKOUT_EDITOR_SHARED_2026_10_22.md).

**INT-007 · primera recepción física · 22/10/2026:** Javier instala la app en
iPhone y aporta capturas de Garmin Connect y vídeo de la sesión en fēnix 8.
Dev confirma workout y calendario guardados sin error; el vídeo acredita carga,
listado de pasos, inicio y avance durante una prueba de banco. Javier señala
que la interpretación de pasos requiere perfeccionamiento: no se da por cerrada
la fidelidad de nombres, rangos, recuperaciones o alertas ni una carrera completa.
Se registra solo evidencia técnica, sin capturas ni métricas privadas en Git.
[Diagnóstico y siguiente tramo](DEVICE_GARMIN_TRAINING.md).

**TRN-026 · 22/10/2026 · dos preparadores y pendientes de fluidez:** Javier
confirma que un alumno debe poder tener dos preparadores activos, por ejemplo
fuerza y carrera. Sustituye como criterio de producto al preparador único de
TRN-008; el código y SQL siguen aplicando todavía el límite anterior. Cada
servicio conserva contenido, permisos, historial y cupo propios. Javier pide
anotar, sin implementar aún, el recorrido complejo de asignación, arrastrar
ejercicios y bloques/series de carrera para reordenarlos y revisar el creador de
carrera. Describirá después el recorrido de asignación deseado.
Javier aclara que el caso de fuerza y carrera es una preparación conjunta:
los profesionales necesitan consultar la planificación compartida para coordinar
sus sesiones. Se prioriza este caso de equipo; compartir planificación requiere
un ámbito autorizado, sin abrir todos los datos privados por añadir un segundo
preparador. Membresía, edición cruzada, comunicación y facturación del equipo
siguen por definir. Esta aclaración tampoco modifica código ni SQL.
[Pendientes y límites](TRAINER_UX_NOTES_2026_10_22.md).

**INT-007 · ampliación iPhone · 22/10/2026:** Javier pide trasladar la prueba
de Garmin al iPhone desde su Mac mediante GitHub. Se conserva el esquema
Runner iPhone y la firma existentes; un preparador deja Release Dev explícito
y abre Xcode sin copiar secretos ni introducir otra integración de Garmin.
La compilación sin firma de CI y la instalación física son evidencias distintas;
la llegada de la primera carrera al reloj sigue pendiente.
[Instalación local](IOS_DEVELOPMENT.md).

**TRN-025 · 22/10/2026 · Preparador abajo, Perfil arriba:** Javier elige la
propuesta de pestaña profesional y avatar superior. Inicio conserva una sola
tarjeta de novedades, sin repetir formularios/chat/técnica. La campana aparece
solo con avisos sin leer; cero avisos la oculta por completo. Se mantienen
historial de vínculos, rutas anteriores y convivencia de planificación. La
pestaña se basa en vínculo activo/anterior o recursos propios autorizados; sin
ellos quedan cuatro destinos. Implementado y verificado en Flutter, instalación
física pendiente. Sustituye el criterio de Perfil inferior de UI-022.
[Implementación y evidencia](ATHLETE_TRAINER_NAVIGATION_2026_10_22.md).

**TRN-024 · 22/10/2026 · trabajo directo y revisión de la app del alumno:** Javier
detiene subagentes y coordinación entre chats y confirma continuar únicamente
con este chat. La autorización anterior de coordinación queda revocada hasta
petición expresa; no se cancelan por ello los encargos independientes de otros
chats. Pide revisar el exceso de contenido profesional en Inicio y dónde ubicar
seguimiento, avisos y pagos. Las alternativas de navegación son propuestas,
todavía sin decisión final ni cambio en el router.
[Estado de los dieciséis puntos y propuesta](TRAINER_STUDENT_UX_2026_10_22.md).

**TRN-023 · 22/10/2026 · navegación de alumnos y vídeos:** Javier pide tarjetas
pulsables para entrar en cada alumno, invitaciones más claras y acceso visible a
su técnica, manteniendo este cambio en Trainer y dejando el rediseño del
deportista para después. Se reutilizan consultas y permisos existentes: Vídeos →
alumno → sesión ejecutada → clips compartidos, con paginación y sin barrer todas
las cuentas. Las demostraciones propias siguen separadas de la técnica del
alumno. Incluye explicación de pruebas privadas y favicon de marca.
[Alcance y comprobaciones](TRAINER_CLIENT_NAVIGATION_2026_10_22.md).

**UI-064 · 22/10/2026 · identidad de la instalación:** Javier pide identificar la
app instalada al no encontrar el seguimiento profesional. Perfil incorpora
versión/build reales, entorno y detalle copiable de revisión/fecha/estado de
fuentes; los metadatos ausentes se declaran desconocidos y no acreditan estar
actualizado. Preparación con estampado Git, sin permisos nuevos ni comprobación
remota de actualizaciones. [Contrato y procedimiento](APP_BUILD_IDENTITY.md).

Este archivo es el índice de las decisiones de producto, dominio y arquitectura
que deben sobrevivir a una conversación concreta. No sustituye a los documentos
especializados: indica qué está acordado, su estado real y dónde se explica.

## Cómo utilizarlo

- **Acordada:** Javier y el equipo han confirmado el criterio, aunque todavía
  no exista implementación.
- **Implementada:** el criterio está reflejado en código o migraciones y se ha
  verificado.
- **Pendiente:** se ha identificado la pregunta, pero todavía no existe una
  decisión que pueda convertirse en regla.
- **Sustituida:** dejó de estar vigente; se conserva la referencia a la decisión
  que la reemplaza para no recuperar accidentalmente el criterio antiguo.

Cuando una conversación confirme o corrija una decisión relevante, esa misma
tarea actualizará este índice y el documento especializado correspondiente
antes de considerarla cerrada. Una omisión en el código no anula una decisión
acordada que todavía esté pendiente de implementación.

## Decisiones

La selección de nuevas semanas de carrera se revisa en PLAN-026, sobre PLAN-022 y PLAN-020/021. PLAN-006/009/014–016 describen versiones piloto sustituidas; sus decisiones históricas conservan versión.

| ID | Fecha | Área | Estado | Decisión | Documento de detalle |
| --- | --- | --- | --- | --- | --- |
| SES-INICIO | 2026-12-26 | Inicio explícito tras la preparación | Validado en iPhone el 28/12/2026 | Javier confirma que solo «Empezar entrenamiento» crea un intento. Volver desde la preparación cancela únicamente la selección temporal. Continuar una sesión ya abierta conserva el intento y sus registros. | `docs/SESSION_CONTROLS_2026_10_08.md` |
| SES-PREPARAR | 2026-12-26 | Opciones de sesión tras iniciar | Implementación local | Javier pide reservar la preparación para revisar y configurar el entrenamiento. La cabecera indica «Antes de empezar» y el menú de tres puntos con las opciones de cierre aparece al iniciar. | `docs/SESSION_CONTROLS_2026_10_08.md` |
| SES-PANTALLA | 2026-12-26 | Un acceso a mantener la pantalla encendida en cada fase | Implementación local | Antes de empezar, el interruptor aparece en la preparación. Al iniciar se conserva la selección y se accede desde Opciones de sesión. El descanso del EMOM sigue determinado por el minuto. | `docs/SESSION_CONTROLS_2026_10_08.md` |
| SES-PAUSAS | 2026-12-26 | Preparación y pausas por sesión | Prueba local | Javier pide agrupar los ejercicios, personalizar descansos antes de empezar y prescindir de un selector de calentamientos. Las pausas son locales a la ejecución, recuperables sin conexión y compatibles con el reloj de cada bloque. | `docs/SESSION_CONTROLS_2026_10_08.md` |
| SES-FICHA | 2026-12-26 | Consulta del próximo ejercicio y revisión al terminar | Implementación local, pendiente de prueba en iPhone | Al cambiar de ejercicio se puede abrir su ficha desde «Después». Al repetir se reutiliza el acceso de la cabecera. La confirmación conjunta y la revisión de series se presentan como acciones separadas. | `docs/SESSION_CONTROLS_2026_10_08.md` |
| SES-LOCAL | 2026-12-26 | Ejecutor local y avance por bloque | EMOM confirmado en iPhone el 28/12/2026, pendiente Android | Javier confirma poder terminar una sesión ya abierta sin red, retomar el reloj tras el bloqueo, pausarlo de forma explícita y elegir el avance por bloque. El EMOM continuo reserva un minuto por serie y permite revisar y confirmar al final. El objetivo nunca acredita por sí solo un resultado. Amplía UI-051. | `docs/SESSION_CONTROLS_2026_10_08.md` |
| INT-007 | 2026-10-22 | Primer envío de carrera a Garmin común al algoritmo y entrenadores | Activo solo en Dev; 109 pruebas de servidor, 1278 Flutter y CI correctas; entrega/reloj pendientes | Javier autoriza continuar solo en Dev y pide reutilización profesional. El servidor proyecta cita y receta publicadas, con revisión y prueba de autoridad algoritmo/asignación; no acepta recetas del móvil. Un servicio puro de carrera/orquestación usa puertos y adaptador Garmin. Endpoint común: alumno propio o preparador sobre su asignación con MFA en JWT/sesión y servicio vigente; la concesión es del alumno, sin Pro adicional. Primera UI en Perfil del deportista, sin cambiar Trainer. Orden persistente por cita, referencias de workout/calendario, lease exclusivo con desconexión y refresh, revalidación antes de efectos y bloqueo de POST inciertos. No omitir recuperaciones ni convertir dosis para encajar; capacidades limitadas explícitas. Javier acredita instalación en iPhone, sesión en Garmin Connect y carga/inicio/avance en fēnix 8; Dev confirma workout y calendario sin error. Instrucciones/rangos/alertas completos siguen en revisión; fēnix 6X sin probar. Ajuste posterior de unidades: 110 pruebas servidor y tipos correctos, handler Dev v2, sin reenviar la sesión. Enviado a Garmin no equivale a recibido en reloj. Sin importación directa, edición/retiro de entregas, conciliador incierto o producción. | `docs/DEVICE_GARMIN_TRAINING.md`, `docs/DEVICE_GARMIN_CONNECT.md`, `docs/DEVICE_RUNNING_CONTRACT_V1.md` |
| INT-006 | 2026-10-22 | Acceso comercial a integraciones y envío al reloj | Acordado y corregido por Javier; control de conexión Garmin aplicado en Dev | Salud y Health Connect quedan disponibles para todos los usuarios, incluido Free; Javier corrige expresamente la interpretación anterior que los reservaba al pago. Las conexiones directas a fabricantes se reservan a Pro vigente o alumnos con servicio profesional vigente, sin exigir Pro adicional al alumno. El envío inicial se limita a prescripciones del algoritmo o asignaciones de entrenador autorizadas; otras sesiones compatibles podrán incorporarse más adelante para esos usuarios con acceso, sin exclusión comercial permanente ni habilitación actual. Comprobar en servidor derechos efectivos, propiedad, prescripción/versiones y permiso del proveedor; Pro no habilita por sí solo cualquier exportación. La pérdida del acceso de pago detiene operaciones comerciales nuevas y conserva el historial y la lectura/importación de Salud/Health Connect. INT-005 aplica el control de acceso de conexión en Dev; no implementa todavía recepción ni envío, ni cambia cobros o Trainer. | `docs/DEVICE_INTEGRATIONS.md`, `docs/DEVICE_RUNNING_CONTRACT_V1.md`, `docs/PRODUCT.md` |
| INT-005 | 2026-10-22 | Alta e integración directa de Garmin | Recorrido nominal conectar/autorizar/desconectar aceptado desde navegador solo en Dev | Activity y Training Enabled/Approved comprobadas. Javier autoriza el bloque de cuenta y su activación/ajustes de prueba solo en desarrollo. Perfil incorpora entrada y ruta interna sobre TRN-025 sin mover navegación. Dominio/puerto Dart y servicio de servidor separados de adaptadores OAuth, HTTP/SQL y AES-GCM; intentos ligados a cuenta/sesión, consumo único, generaciones, identidad exclusiva, permisos efectivos y retirada con lease/refresh rotado; sin secretos en cliente. Diez pruebas Flutter nuevas, 93 de backend, tipos estrictos, SQL/concurrencia, raíz 1270 correctas/una omisión previa y CI 39780738347 correcta. Migración aplicada, cuatro secretos cargados sin imprimir y handlers Dev v4. Tras un primer retorno fallido de causa no identificada, se corrige texto UTF-8 y añade diagnóstico sin datos privados. Segundo intento real: capturas y Dev acreditan conexión generación 2, ambos permisos, grant cifrado e intento consumido. Javier confirma desconexión y Dev acredita retirada satisfactoria con permisos, grant, identidad y trabajos limpiados. No acredita móvil o variantes negativas manuales, cubiertas por pruebas automatizadas. Próximo bloque recomendado único: prescripción de carrera autorizada/versionada a Training API y comprobación en reloj; recepción, conciliación externa y limpieza al borrar cuenta siguen pendientes. Salud Free, historial, prescripción, Trainer y producción se conservan. | `docs/DEVICE_GARMIN_CONNECT.md`, `docs/DEVICE_PROVIDER_ACCESS_2026_10_21.md`, `docs/DEVICE_INTEGRATIONS.md` |
| TRN-022 | 2026-10-21 | Continuidad del preparador y acceso visible del alumno | Código y contratos aplicados en Dev; distribución y aceptación real se acreditan aparte | Dentro de los dieciséis puntos, Javier pide recuperar sesiones y hacer visibles formularios, conversación y técnica. Trainer reutiliza el binding y proyección únicos del editor de ADMIN con persistencia privada propia para biblioteca/nuevas versiones; hijos de programa y adaptación mantienen integración pendiente. Inicio muestra seguimiento solo con recursos propios confirmados, con avisos persistentes y lectura explícita; abrir no completa tareas ni implica leer. Un fallo sin recursos confirmados no muestra sección profesional vacía. Los vídeos preparados se reutilizan desde el creador común sin otra reserva; subirlos no los asigna automáticamente. No incorpora push con app cerrada, cobros reales ni acceso administrativo a datos privados. | `docs/TRAINER_STUDENT_RECOVERY_2026_10_21.md`, `docs/TRAINER_STUDENT_NOTICES.md`, `docs/TRAINER_SESSION_WORK_DRAFTS.md` |
| ADM-008 | 2026-10-21 | Recuperar sesiones y portada de pendientes | Código y contrato Dev verificados; primera publicación web y recuperación comprobadas | Javier autoriza empezar por conservar sesiones incompletas y reunir los pendientes de ADMIN. Se mantiene el diseño actual del editor, su ventana, Compacto y publicación conjunta. Cualquier otro cambio de diseño o función del acopio requiere enseñarle antes una propuesta. Recuperación mediante extensión opcional compartida, contexto oficial privado, posición estable del programa y recibo de finalización; Trainer conecta su adaptador por separado. También pide corregir el calendario en inglés: localización oficial es_ES en ADMIN/Trainer. Sin cambios de kilos, RM, algoritmo ni producción. | `docs/ADMIN_SESSION_RECOVERY_2026_10_21.md` |
| TRN-021 | 2026-10-21 | Recuperación privada de programas y petición por cuenta | Servidor e interfaz compartida verificados en Dev; Trainer publicado y comprobado por HTTPS/Chrome | Dentro de los dieciséis puntos, Trainer reutiliza GuidedWorkRepository, GuidedWorkController y el editor de ADMIN mediante su propio adaptador. Un trabajo admite campos incompletos, revisión esperada y recibo inmutable; finalizar compara el estado guardado y crea la versión privada atómicamente. La URL conserva el UUID y la base; el recibo final propio se recupera con MFA aunque se retire el acceso, sin nuevos efectos. Cuotas técnicas iniciales, retención sin purga automática y descarte sin borrar sesiones. El transporte común fija la sesión de la cuenta antes de enviar; las nuevas RPC exigen además expected_owner. No concede permisos ADMIN ni acredita borradores de sesiones internas, cobros o distribución móvil. | `docs/TRAINER_PROGRAM_WORK_DRAFTS.md`, `docs/TRAINER_ACCOUNT_REQUESTS.md` |
| INT-004 | 2026-10-21 | Salud e historial personal en la app del deportista | Integrado y verificado en código y Dev; distribución y prueba física principales pendientes | Javier autoriza consumir el plugin común y conservar carreras por cuenta. Perfil incorpora Carreras de Salud con lectura e importación explícitas; una conexión estable por propietario/canal conserva revisiones, CAS, recibos y generación de borrado. Volver a leer una revisión antigua no la vuelve actual. La consulta vacía o retirar permisos no borra historial. Datos privados sin acceso especial de ADMIN o preparadores; importar no crea ni completa citas/resultados. iOS consume el lector nativo; Android conserva mínimo 24 y aún no integra Health Connect en la app principal; web puede consultar historial sin lectura nativa. Una prueba física del laboratorio no acredita este consumidor. | `docs/DEVICE_RUNNING_HISTORY.md`, `docs/DEVICE_HEALTH_APP_HANDOFF.md`, `docs/DEVICE_INTEGRATIONS.md` |
| TRN-020 | 2026-10-21 | Mejoras comunes y portales independientes | Criterio ratificado; ampliación de los dieciséis puntos en curso | Javier autoriza el alcance profesional completo y trabajo coordinado con agentes. Reafirma que programas, sesiones y ejercicios comparten composición y reglas reutilizables; ADMIN y Trainer son consumidores independientes mediante adaptadores, sin importar el código de una app desde otra ni heredar permisos. Las mejoras generales se implementan una vez y se conectan en cada consumidor; publicación oficial, contenido privado y asignación conservan sus contratos de servidor. Trainer mantiene enlace externo HTTPS o subida de vídeo; ADMIN ofrece solo subida por su adaptador, conservando medios previos. No acredita funciones pendientes, precios, pasarela ni pruebas físicas como terminados. | `docs/TRAINER_OPERATIONAL_WORKFLOW.md`, `docs/PROFESSIONAL_DELIVERY_COORDINATION.md`, `docs/ARCHITECTURE.md` |
| INT-003 | 2026-10-21 | Ensayo aislado de carrera desde Salud y Health Connect | Lectura física iPhone aceptada parcialmente; ampliado por INT-004 | Javier autoriza el ensayo independiente de lectura explícita de siete días. Confirma dos carreras de Garmin Connect en Salud, precisión de pantalla compatible, descarte al volver de Garmin, relectura sin duplicados y retirada/restauración del permiso. Se comparte solo el resumen técnico autorizado. No concede API Garmin ni prueba Android. La extracción posterior del plugin compila en CI; esa lectura física anterior no acredita por sí sola el plugin reinstalado ni la app principal. INT-004 conecta después el consumidor y la persistencia con su aceptación propia pendiente. | `docs/DEVICE_HEALTH_READ_PROBE.md`, `docs/DEVICE_HEALTH_APP_HANDOFF.md`, `labs/health_read_probe/README.md` |
| TRN-019 | 2026-10-21 | Ejercicios profesionales privados y medios | Implementados, verificados y publicados en Dev; aceptación física pendiente | Se reutiliza `ExerciseForm` de ADMIN mediante adaptador. Origen coach privado, revisiones inmutables, selección en sesiones/programas y lectura del alumno por receta asignada; no aumenta cuotas personales. Javier confirma límites técnicos configurables de 500 ejercicios (incluidas versiones conservadas) y 1.000 imágenes reservadas de hasta 500 KB, independientes de plazas y precios. Imágenes privadas sin sobrescritura; vídeo mediante URL externa. La app del deportista se adapta en esta entrega, sin acreditar instalación física. Harbiz sirve para contrastar necesidades sin reducir capacidades propias. | `docs/TRAINER_PRIVATE_EXERCISES.md` |
| INT-002 | 2026-10-21 | Dominio puro de importación y asociación de carrera | Implementado y verificado en paquete aislado; sin integración de apps/proveedores | Javier autoriza continuar el dominio y sus pruebas sin tocar entrenadores. `device_activity_core` no tiene dependencias de ejecución y mantiene observaciones, transiciones de importación, coincidencias y asociación revisada separados de Flutter/servidor/Trainer. Conserva precisión, tiempos, procedencia, cuarentena e idempotencia; no crea ejecuciones ni resultados. El futuro adaptador deberá comprobar permisos y aplicar checkpoints atómicamente. El workflow valida el paquete y evita publicar ADMIN cuando solo cambia este dominio aislado y su documentación/CI. Conectores, persistencia, RLS y prueba real siguen pendientes. | `docs/DEVICE_INTEGRATIONS.md`, `docs/DEVICE_RUNNING_CONTRACT_V1.md`, `packages/device_activity_core/README.md` |
| TRN-018 | 2026-10-21 | Plataforma profesional y dos circuitos comerciales | Alcance confirmado; implementación parcial, precios/proveedor pendientes | Javier exige biblioteca propia de ejercicios, sesiones y programas reutilizables con cualquier alumno; planificación y calendario, seguimiento y cobros del servicio. La contratación del preparador debe admitir tramos configurables de alumnos activos. No se publica su contenido en EntrenaOP. Se mantienen separados cupo, Pro, vínculo y pagos, sin creaciones/medios infinitos; límites técnicos concretados después en TRN-019. Relojes se trabajan en otro chat y no amplían este cambio. Los cobros vuelven al alcance completo, sin fijar tarifas ni proveedor. | `docs/TRAINER_PLATFORM.md` |
| TRN-017 | 2026-10-21 | Programas privados y agenda del preparador | Implementados, verificados y publicados en Dev; aceptación humana con alumno pendiente | Se extrae el montaje completo de programas de ADMIN al creador compartido con adaptadores, conservando sus funciones editoriales. El preparador crea/revisa versiones privadas, monta sesiones reutilizadas o creadas dentro, elige fase y fechas y entrega una tanda atómica e idempotente. Las recetas fijadas no cambian al revisar la biblioteca. La agenda mensual muestra solo sus pautas y resultados y señala paginación parcial; navegación común y guard de salida. Trece contratos SQL, 45 contenciones locales y baterías correctos. Publicación 834e3b6 acreditada por HTTPS y sesión de Chrome, incluida navegación accesible. No hay pagos ni ejercicios profesionales propios en esta entrega. | `docs/TRAINER_PRIVATE_PROGRAMS.md` |
| INT-001 | 2026-10-21 | Dispositivos y actividades comunes a las tres apps | Alcance acordado; contrato V1 y acceso público documentados, sin conectores implementados | Javier aprueba un bloque común de deportista, ADMIN y entrenadores, empezando por contrato y acceso para carrera. Reafirma Clean Architecture y exige aislar el trabajo profesional activo. Salud de Apple, Health Connect, Garmin, COROS, Suunto y Huawei son objetivo de cobertura, con capacidades verificadas por canal/dispositivo, sin promesa universal. Se separan prescripción, actividad externa y resultado confirmado; importar no completa pautas ni cambia el motor. La comprobación es documental, sin altas, credenciales ni relojes probados; Garmin no dispone de API para EntrenaOP. No se modifican ahora Trainer, asignaciones, creadores, SQL, derechos comerciales ni producción. | `docs/DEVICE_INTEGRATIONS.md`, `docs/DEVICE_RUNNING_CONTRACT_V1.md`, `docs/DEVICE_PROVIDER_ACCESS_2026_10_21.md` |
| TRN-016 | 2026-10-21 | Sesión privada → pauta → ejecución → resultados | Implementada, verificada y publicada en Dev; aceptación humana con alumno pendiente | Javier pide el recorrido reutilizando los creadores y aprovechar Harbiz. El portal consume el editor común y comparte con ADMIN su lector. La pauta fija versión y etapa aceptada; el alumno usa agenda/ejecutor/historial sin otra compra Pro. El preparador consulta solo resultados de sus asignaciones, incluso tras baja; ADMIN ajeno no recibe acceso. Revisar crea otra versión, reintentos conservan la orden y la baja retira pendientes sin interrumpir ejecuciones. Programas privados, subidas y pagos no se incluyen aquí. | `docs/TRAINER_PRIVATE_WORKOUTS.md` |
| ADM-003 | 2026-10-21 | Papelera de programas guiados | Publicada y comprobada en Chrome, ADMIN y Supabase Dev; ampliada por ADM-004 | Javier pide borrar y recuperar programas sin eliminar sesiones reutilizadas. La papelera agrupa todas las versiones de una familia y oculta sus trabajos vinculados; el trabajo incompleto también puede retirarse y recuperarse por separado. Conserva IDs, recetas, enlaces, portadas, seguimientos y resultados. Recuperar mantiene borradores y devuelve las antiguas publicaciones como retiradas, sin republicación automática. No hay vaciado automático. El borrado físico manual se añade en ADM-004. RPC administrativas con MFA, lote/revisión para rechazar peticiones obsoletas y bloqueos compartidos con autoría. Solo Dev. | `docs/ADMIN_PROGRAM_TRASH_2026_10_21.md` |
| ADM-004 | 2026-10-21 | Papelera de sesiones y eliminación definitiva manual | Publicada y comprobada en ADMIN, Supabase Dev y Chrome | Javier pide borrado definitivo confirmado desde papelera y el mismo recorrido para sesiones. Purgar un programa elimina su familia/trabajos propios, nunca sus sesiones; seguimientos bloquean la purga. Una sesión oficial se retira por versión; referencias a programas/calentamientos y citas activas bloquean la retirada. Se recuperan borradores editables o publicaciones retiradas sin republicar. Purga de sesión bloqueada por cualquier referencia o entrenamiento, incluidos trabajos JSON e historial deportivo. Propiedad, MFA y lote/revisión en servidor; DELETE cliente oficial cerrado y URLs purgadas no resucitan trabajo. Sin vaciado automático ni limpieza de archivos/respaldos; Dev únicamente. | `docs/ADMIN_TRASH_DELETION_2026_10_21.md` |
| ADM-002 | 2026-10-20 | Recuperación y observabilidad Dev | Activada y comprobada el 21/10: copia cifrada disponible, ensayo aislado y registro real de errores | Javier pide copias y errores para recuperar el trabajo en pruebas. Se activa copia cifrada diaria fuera de Dev, con siete días de retención y límites, ensayo de datos/Storage en contenedor sin red, evidencia privada y recogida de errores reducida a códigos sin datos personales. El inventario de roles sin contraseñas prepara únicamente los ausentes del contenedor de ensayo. No se habilita restauración remota ni se atribuye respaldo a Bunny/secretos externos. La credencial queda limitada a Dev y la frase de cifrado debe conservarla el propietario. El 21/10 Javier autoriza retirar los ZIP ADMIN antiguos y conservar cinco recientes más la versión publicada, con actions:write solo en un job posterior al despliegue, sin credenciales de Supabase/Hostinger ni retirada de copias de datos. La pregunta sobre borrar programas no autoriza borrar datos; la retirada del catálogo existente conserva referencias. | `docs/DEV_RECOVERY_2026_10_20.md` |
| ADM-001 | 2026-10-20 | Operaciones administrativas | Implementada y verificada en ADMIN y Supabase Dev | Javier autoriza historial editorial, calidad del catálogo, soporte y estado del sistema, aprovechando referencias públicas de productos. Historial oficial desde su activación, comparación y recuperación idempotente de sesiones/programas como borrador independiente; avisos accionables separados de pendientes; soporte limitado al responsable de cuentas; manifiesto del despliegue y conexión puntual reales. RLS y MFA conservados, sin auditar contenido personal. La primera entrega no conectaba copias/registros; ADM-002 acredita después la copia y recogida reales. | `docs/ADMIN_OPERATIONS_2026_10_20.md` |
| UI-063 | 2026-10-20 | Eficiencia de autoría ADMIN | Implementada y verificada en ADMIN | Javier autoriza duplicar sesiones como borradores independientes mediante el creador actual, resumen al plegar, deshacer la retirada de una posición con sus ajustes y estado editorial/versión explícitos. La copia solo se guarda al confirmar, sin alterar la fuente; se conservan reutilización y publicación conjunta. | `docs/PROGRAM_AUTHORING_WORKSPACE_2026_10_20.md` |
| UI-062 | 2026-10-20 | Creadores y Compacto; autoría conjunta del programa | Implementada y validada en Flutter y Supabase Dev; aceptación manual pendiente | Javier concentra en este chat creadores y Compacto y pide corregir personalización de series mediante los componentes compartidos. Confirma guardar sesiones como borradores dentro del programa, revisar el conjunto y publicar programa y sesiones nuevas en una operación atómica al final. Se conservan reutilización y visibilidad suelta opcional; no exige publicar cada sesión antes de incorporarla. La creación y edición contextual mantienen abierto el programa, sin copiar otro creador. Tras comparar edición en página y ventana, Javier elige finalmente la ventana existente para focalizar la sesión y pide reutilizarla sin rediseño ni selector. Confirma después la sesión escrita en las tarjetas del programa mediante el lector existente, con Editar sesión directo a la ventana en un clic y calentamiento/ajustes desplegables. Acepta ese recorrido y pide contenido plegable por sesión y botón principal naranja para editar; se conserva la revisión final conjunta. Sustituye la prueba de edición desplegada en página; se corrige el cambio de Tabata retirando solo huecos automáticos intactos, conservando contenido y límites de cada formato. La revisión posterior cubre superserie/circuito/EMOM/AMRAP: no aplica excepciones ocultas ni interpreta segundos/metros como repeticiones; conserva los valores al volver de formato durante la edición, guardando solo la receta activa. Javier confirma que los programas Dev son datos de prueba prescindibles y permite modificarlos o rehacerlos durante las comprobaciones, sin extenderlo a producción. Confirma mantener kg opcionales y RIR por repeticiones compatibles, sin añadir RM ni cambios de adaptación. Sustituye ese requisito de autoría de UI-058/PRG-009; la publicación independiente desde Sesiones sigue disponible. | `docs/PROGRAM_AUTHORING_WORKSPACE_2026_10_20.md`, `docs/PROGRAMAS_GUIADOS.md` |
| TRN-015 | 2026-10-21 | Cartera duradera e historial tras la baja | Criterio confirmado; cartera y etapas implementadas y verificadas en Dev | Javier corrige que el preparador pierda su historial al acabar el vínculo: ficha inactiva, sin plaza ni nuevas pautas, con continuidad al volver. Se conservan resultados/consulta del alumno y el historial propio del preparador, sin acceso a nuevos datos personales ajenos; las asignaciones futuras aplicarán estos derechos. Cartera única, etapas, archivo reversible y vuelta mediante nueva aceptación implementados; historial deportivo propio del servicio incorporado en TRN-016 y purga definitiva pendiente. Precios/pasarela se posponen tras infraestructura. | `docs/TRAINER_CLIENT_LIFECYCLE.md` |
| TRN-013 | 2026-10-21 | Entrega integrada del espacio profesional | Implementación transversal en curso; fechas en segundo plano | Javier pide desarrollar el alcance profesional y su integración en el deportista en un esfuerzo conjunto, con nueve días como objetivo. Incluye autoría privada reutilizada, programas, asignaciones, app del alumno, resultados, operativa y contratación. No se interpreta como permiso para omitir pruebas, inventar condiciones comerciales o publicar producción. Después pide centrarse en avanzar sin insistir en las fechas; no se usa el calendario propuesto como compromiso de entrega ni acreditación de funciones terminadas. | `docs/TRAINER_APP.md` |
| TRN-014 | 2026-10-21 | Convivencia de pautas profesionales y automáticas | Aviso conectado a Inicio y agenda; asignaciones privadas implementadas en Dev por TRN-016 | Javier elige que ambos planes convivan, con aviso de coincidencias y sin sustitución automática. Se detecta coincidencia por fecha entre sesiones de entrenador y algoritmo pendientes/en curso; no se diagnostica solapamiento horario o carga deportiva. El aviso no modifica sesiones. Inicio conserva el acceso a la sesión profesional aunque el plan automático necesite revisión y reconoce su origen. TRN-016 conecta asignaciones privadas en Dev; falta aceptación humana con dos cuentas. | `docs/TRAINER_APP.md` |
| TRN-011 | 2026-10-21 | Publicación y piloto profesional | Publicado y entrada humana TOTP verificada en Dev | Javier solicita publicar trainer.entrenaop.es conectado a Dev y habilitar su cuenta existente como preparador para probar TOTP antes de las asignaciones. Se prepara carpeta y paquete propios; cinco plazas operativas de ensayo, sin cobros ni Pro adicional. Se corrige la resolución de trainer_app en CI; no se amplía la cuenta FTPS de ADMIN. Javier confirma de nuevo la acción inmediata y Hostinger acredita el subdominio en public_html/trainer; se concede y audita la primera alta operativa de Dev. Paquete cargado y verificado por HTTPS; formulario visible en Chrome. Javier completa TOTP; panel con 0/5 plazas, consultas y sesión tras recarga verificados. Cada identidad usa su propio autenticador; la cuenta de Javier reutiliza el existente sin compartir permisos. | `docs/TRAINER_HOSTING_2026_10_21.md` |
| TRN-012 | 2026-10-21 | Pagos de alumnos a preparadores | Objetivo confirmado; pasarela y condiciones pendientes | Javier aclara que el alumno paga al preparador por entrenarlo y pide facilitar ese cobro desde el espacio web. El preparador paga a EntrenaOP por herramientas y cupo; el alumno no necesita otra suscripción EntrenaOP para el servicio asignado. Ambos circuitos y Pro personal se mantienen separados. Proveedor, recepción de fondos, comisiones, facturación, devoluciones e impago requieren un bloque propio; no se activan cobros aquí. | `docs/TRAINER_PAYMENTS.md` |
| TRN-010 | 2026-10-21 | Entrada profesional web, MFA y presencia contextual | Acceso/clientes implementados y verificados en Dev; piloto y asignaciones pendientes | Javier confirma panel profesional independiente en trainer.entrenaop.es, con identidad EntrenaOP y TOTP obligatorio, sin permisos administrativos. Una identidad puede ser admin, entrenador y alumno de otra persona simultáneamente. ADMIN controla accesos y cupos. El alumno recibe contenido en su app habitual; las secciones de entrenamiento profesional solo aparecerán con contenido asignado. Contratación autónoma web, precios y cuotas por alumnos/contenido/recursos requieren un contrato posterior; no se habilitan cobros. | `docs/TRAINER_APP.md`, `docs/TRAINER_PORTAL_2026_10_21.md` |
| TRN-009 | 2026-10-20 | Creación personal del alumno vinculado | Criterio acordado; cuotas vigentes conservadas y comprobadas en Dev | Javier rechaza que recibir entrenamiento mediante un preparador conceda creación personal ilimitada. La vinculación no concede Pro ni aumenta las cuotas personales: Free conserva ocho ejercicios propios y cuatro sesiones propias; un Pro individual conserva sus derechos independientes. El acceso incluido cubre el servicio asignado, sin que consumirlo deba exigir otra compra. Asignaciones y acceso efectivo a ellas siguen pendientes de implementar. | `docs/PRODUCT.md`, `docs/TRAINER_APP.md` |
| TRN-008 | 2026-10-20 | Preparador único y base del vínculo | Contrato base implementado y probado en Dev; integración profesional pendiente | Javier confirma un único preparador activo por alumno en el piloto. Se incorpora acceso profesional manual con cupo y revisión, auditoría de gestión, invitación secreta con vista previa/aceptación, cierre de vínculo por cualquiera de sus partes y protección SQL del preparador único y la última plaza. La configuración manual queda deshabilitada y sin concesiones reales. No implementa aún panel, contenido privado, asignaciones, resultados ni acceso incluido. | `docs/TRAINER_ACCESS_2026_10_20.md`, `docs/TRAINER_APP.md` |
| TRN-007 | 2026-10-20 | Creador completo de sesiones compartido | Implementado y verificado; portal profesional pendiente | Javier pide recuperar los acuerdos de la nube y comenzar. WorkoutEditorPage traslada el creador de ADMIN a workout_editor_ui: receta, formatos, carrera, calentamiento y protección de salida comunes; catálogo, guardado, textos, visibilidad editorial y navegación inyectados por el consumidor. ADMIN conserva su API y las operaciones autorizadas existentes. Se corrige la detección de cambios al mostrar variaciones vacías que heredan valores comunes. Sin copiar otro editor, paquetes externos nuevos, migraciones ni permisos profesionales. | `docs/TRAINER_APP.md`, `docs/ARCHITECTURE.md` |
| COST-001 | 2026-10-19 | Coste de infraestructura | Prioridad acordada; revisión inicial de lectura realizada | Javier pide minimizar costes de desarrollo y producción y evitar gasto innecesario al publicar. Reutilizar servicios existentes, medir almacenamiento y transferencia y revisar el impacto completo antes de contratar planes, complementos o recargas. No reducir verificaciones por ahorrar ejecuciones gratuitas. Revisión de presupuestos y cuotas de proveedores sin cambiar suscripciones, producción ni datos. Retención de versiones y separación de organizaciones antes de pagar Supabase son recomendaciones pendientes, no cambios autorizados o aplicados. | `docs/COST_CONTROL.md` |
| UI-061 | 2026-10-20 | Confirmaciones coherentes en programas guiados | Corregida, verificada y aceptada visualmente por Javier | Javier muestra en iPhone Cancelar y Dejar programa pegados y solicita revisar la coherencia con la app. Dejar, pausar, elegir plaza Free, avanzar y completar reutilizan EntrenaDialog y EntrenaDialogActions: acciones verticales del mismo ancho, separadas 10 px y dentro del contenido desplazable. Cancelar tiene prioridad y Dejar programa usa el estilo de peligro existente. Análisis limpio, veinte casos de distribución, 76 pruebas relacionadas y 1.128 raíz correctas con una omisión previa; capturas de widgets reales revisadas. Sin cambios en operaciones, derechos, SQL, tema global o ADMIN. Javier confirma después el 20/10 que se ve bien y mantiene la continuidad con otros botones. La aceptación visual no acredita los recorridos comerciales de Free/Pro. | `docs/VISUAL_DESIGN.md`, `docs/PROGRAMAS_GUIADOS.md` |
| UI-060 | 2026-10-19 | Maquetación del creador de programas | Implementada y verificada en ADMIN; aceptación física pendiente | Javier solicita revisar todo el creador tras detectar etiquetas sobre botones. Las etiquetas del formulario ocupan su propia línea y mantienen nombre accesible; títulos y acciones e interruptores se redistribuyen con poco ancho o texto grande. Categorías y calentamientos admiten nombres completos, y el reintento de guardado puede desplazarse. Se conservan estilo Compacto, campos, versiones y publicación. Matriz de doce configuraciones y batería ADMIN completa. | `docs/ADMIN_PROGRAM_CREATOR_LAYOUT_2026_10_19.md`, `docs/VISUAL_DESIGN.md` |
| PRG-009 | 2026-10-19 | Sesiones sueltas y descubrimiento | Implementado y verificado en Flutter y Supabase Dev; aceptación física pendiente | Javier confirma Mostrar en Sesiones de EntrenaOP por sesión, sin ocultar por modalidad, conservando reutilización en varios programas. Creación desde programa desmarcada y suelta marcada; revisión permite cambiar la marca también de sesiones existentes sin alterar receta/enlaces/historial. El creador de programas muestra y permite cambiar la visibilidad con un interruptor que guarda al momento mediante la operación existente; se mantiene el control en la ficha. Selector y listado también indican el estado, distinguiendo borrador de publicación. Búsqueda también por ejercicios incluidos, sin tildes. Chips solo de categorías activas con programas publicados vigentes; ADMIN conserva todas. Matiza UI-054: el catálogo de autoría sigue común y la presencia en el escaparate es optativa. | `docs/SESSION_LIBRARY_EDITORIAL_2026_10_19.md`, `docs/PROGRAMAS_GUIADOS.md` |
| PRG-008 | 2026-10-19 | Catálogo directo en Biblioteca | Implementado y verificado en Flutter; aceptación física pendiente | Javier elige catálogo directo, descarta paginador y «Ver más» y confirma categorías pequeñas deslizables. Búsqueda y Filtros en una fila; Mostrar solo se despliega al solicitarlo. Las categorías activas de ADMIN aparecen como chips horizontales y se combinan con texto/modalidad. El Cubit reúne las tandas del repositorio en una lista finita, descarta respuestas antiguas y conserva tarjetas al volver de la ficha. Se mantienen tarjetas compartidas, anchos, pestañas y estilo Compacto de los otros chats. Sin cambios de ADMIN, servidor, datos ni ejecutores. | `docs/PROGRAMAS_GUIADOS.md`, `docs/PRODUCT.md` |
| UI-059 | 2026-10-19 | Formularios con estilo Compacto | Implementado y verificado en Flutter; aceptación física pendiente | Tras revisar las previews, Javier autoriza Compacto en deportista y ADMIN, con coherencia general y todas las opciones. El tema común reduce contornos/relleno; los controles compartidos agrupan valores según contenido, ancho y escala, limitan el ancho en escritorio y conservan formatos, máscaras, RIR histórico, opcionalidad y teclado UI-057. Se verifican siete formatos, carrera, calentamientos y guardado administrativo con valores por serie. Sin otro creador, dependencias, cambios deportivos o de servidor. Análisis limpio en los cuatro proyectos, 1.084/220/32/13 pruebas correctas y capturas de widgets reales; no hay móviles físicos conectados para acreditar teclado nativo. | `docs/COMPACT_FORMS_2026_10_19.md`, `docs/VISUAL_DESIGN.md` |
| UI-058 | 2026-10-19 | Vista previa y revisión antes de publicar en ADMIN | Implementada, validada y publicada en ADMIN Dev | Javier pide revisar sesiones y programas antes de publicar y subir la mejora validada al subdominio Dev; añade el favicon de marca. Guardar y revisar usa el ID y la finalización existentes. La vista reúne ficha, fases, sesiones y calentamientos, con problemas bloqueantes separados de sugerencias opcionales y confirmación expresa. Se releen contenido y disponibilidad al confirmar, manteniendo RPC/permisos/versión y publicación independiente de sesión y programa. No ejecuta entrenamientos ni publica contenido durante la comprobación. | `docs/ADMIN_PUBLICATION_REVIEW_2026_10_19.md`, `docs/PROGRAMAS_GUIADOS.md` |
| WEB-006 | 2026-10-19 | Publicación automática de ADMIN Dev | Activada y publicada desde GitHub; HTTPS y Chrome comprobados | Javier pide publicar mejoras validadas del admin sin subir ZIP a mano. GitHub Actions valida y compila el commit de main, conserva el artefacto y publica por FTPS con una cuenta confinada a la carpeta del admin, mediante recursos por versión y activación final del índice. Se contrasta el resultado por HTTPS y se intenta restaurar la entrada anterior si falla. Secretos fuera del repositorio y activación explícita del acceso persistente; no ejecuta migraciones ni modifica producción o la web principal. | `docs/ADMIN_DEPLOYMENT_2026_10_19.md` |
| UI-057 | 2026-10-19 | Pulido general de teclado y formularios | Implementado y verificado en Flutter; aceptación física pendiente | Javier solicita revisar toda la app por teclados persistentes, colisiones y campos descompensados. Política común de toque exterior y pérdida de foco por encima del Navigator; campos adaptables, selectores completos, tiempos legibles y correcciones de acceso/evaluación/disponibilidad. Se conservan edición, acciones, borradores, escalado de texto y reglas deportivas. Análisis limpio en las dos apps y los dos paquetes, 1.038/176/32/13 pruebas correctas con las omisiones existentes y 157 capturas generadas para revisión. Sin cambios de servidor, datos, dependencias ni despliegue. | `docs/UI_POLISH_2026_10_19.md`, `docs/VISUAL_DESIGN.md` |
| WEB-005 | 2026-10-19 | ADMIN de uso exclusivo en subdominio conectado a Dev | Publicado en Dev; entrada remota comprobada | Javier confirma que será el único administrador y autoriza publicar admin.entrenaop.es en Hostinger conectado a desarrollo. La cuenta coincide con la del deportista: basta cambiar una vez su contraseña. Tras comunicar que la recarga vuelve a pedirla, se da acceso directo al QR y el cambio de contraseña queda opcional, sin relajar la verificación TOTP ni el requisito MFA del servidor. Se prepara un paquete aislado y cabeceras de seguridad. El usuario introduce credenciales y factores; no se modifica Supabase de producción ni la web principal. Historial propio y otras mejoras quedan posteriores. WEB-005 corrige el identificador duplicado de la anotación administrativa anterior; WEB-003 sigue correspondiendo a la web pública del 09/10. | `docs/ADMIN_HOSTING_2026_10_19.md`, `docs/ARCHITECTURE.md` |
| UI-056 | 2026-10-19 | Recuperación de trabajo e idempotencia en programas guiados | Implementada y verificada en ADMIN y Supabase Dev | Javier pide continuar las mejoras de fiabilidad del admin. Se persiste trabajo incompleto privado por administrador, con URL estable, guardado automático/manual, recuperación desde catálogo y revisión optimista del mismo trabajo. Guardar en catálogo conserva la validación editorial y registra atómicamente el resultado para reintentar sin duplicar versiones. No cambia la publicación explícita ni el catálogo del deportista. Límites de conexión, concurrencia entre trabajos distintos y alcance de idempotencia documentados. | `docs/ADMIN_DRAFT_RECOVERY_2026_10_19.md`, `docs/PROGRAMAS_GUIADOS.md` |
| UI-055 | 2026-10-19 | Autoría contextual de programas guiados | Implementada y verificada en ADMIN local | Javier autoriza revisar y resolver ineficiencias del admin. Cada fase permite crear con el editor existente o elegir del catálogo; guardar → revisar → publicar explícitamente → incorporar la versión a su fase. Borradores pendientes visibles y recuperables durante el montaje; calentamiento creado y adjuntado desde su sesión. Se conservan catálogo común, permisos, publicación independiente y versiones. La recuperación persistente y la idempotencia del programa se completan posteriormente en UI-056. | `docs/ADMIN_AUTHORING_2026_10_19.md`, `docs/PROGRAMAS_GUIADOS.md` |
| UI-054 | 2026-10-19 | Catálogo administrativo de sesiones y programas guiados | Implementada y verificada en ADMIN local y Dev | Javier confirma el catálogo común: las sesiones generales publicadas se pueden usar sueltas y en varios programas guiados. ADMIN muestra en cada sesión los programas que la usan, con versión, estado y acceso al editor; una repetición dentro de la misma versión no duplica el uso. El catálogo guiado organiza resumen, modalidad, estado, categorías y acciones; incorpora búsqueda y filtros sin cambiar autoría, publicación ni permisos. | `docs/PROGRAMAS_GUIADOS.md`, `docs/ADMIN_NAVIGATION_2026_10_19.md` |
| UI-053 | 2026-10-19 | Editor de series en móvil | Corrección implementada; aceptación física pendiente | Javier comunica teclado persistente, contador desactualizado y campos desproporcionados. El contador se calcula desde las series actuales y RIR refleja la elección inmediatamente; añadir/quitar/igualar conserva el borrador. Campos compartidos de ancho uniforme, una columna en móvil y dos cuando caben con el tamaño de texto; RIR compacto y unidades de tiempo separadas de los dígitos. Tocar fuera o arrastrar cierra el teclado del editor personal. Sin cambios deportivos, de datos, permisos ni dependencias. | `docs/VISUAL_DESIGN.md` |
| UI-052 | 2026-10-19 | Organización local de ADMIN | Implementada; recorrido autenticado ADMIN → Biblioteca de la app comprobado en Dev | Javier confirma revisar y ordenar ADMIN en local antes del subdominio, con navegación lateral agrupada. Contenido reúne programas guiados, sesiones, calentamientos y ejercicios; Preparación deportiva contiene Preparaciones; Gestión conserva Cuentas y Pro según COM-017; Herramientas reúne los laboratorios de rendimiento y flexiones. Se conservan URLs, guardados, publicación, permisos y guards de borrador. La antigua portada queda dedicada a Preparaciones. Sin despliegue, DNS, cambios de servidor ni adelantar el portal profesional. | `docs/ADMIN_NAVIGATION_2026_10_19.md`, `admin_app/README.md` |
| UI-051 | 2026-10-19 | Ejecución automática de Tabata | Implementada y verificada en Flutter; aceptación física pendiente | Javier pide que Iniciar encadene automáticamente todo el Tabata con opción de pausa. Un reloj de bloque conserva preparación inicial de 3 s y ocho trabajos de 20 s con recuperaciones de 10 s, incluida la última. Pausa/reanudación en cualquier fase y recuperación local al volver. No inicia el bloque siguiente hasta Continuar. Los tiempos quedan como borradores revisables, sin confirmar resultados ni inventar carga/esfuerzo. Un fallo de conservación pausa el avance y permite reintentar. | `docs/SESSION_CONTROLS_2026_10_08.md`, `docs/PRODUCT.md` |
| TRN-005 | 2026-10-18 | Público del espacio profesional | Acordada; implementación pendiente | Javier confirma que quiere ayudar principalmente a preparadores de oposiciones. El espacio profesional se integra en la especialización de EntrenaOP y usa la app actual para los clientes; no se abre un producto independiente de entrenamiento general. Esta orientación no amplía las pruebas soportadas por el algoritmo ni resuelve los pendientes deportivos de TRN-002 o las tarifas y derechos propuestos en TRN-004. | `docs/PRODUCT.md` |
| PRG-007 | 2026-10-18 | Ancho en Biblioteca, categorías y búsqueda | Implementado y verificado en desarrollo; aceptación móvil pendiente | Javier valida Inicio y autoriza Biblioteca a ancho completo en móvil y columnas en escritorio, con la tarjeta compartida. Confirma varias categorías por programa y una principal visible, catálogo administrable y creación desde el mismo creador. Guardado atómico de borrador/clasificación, nombres únicos normalizados, desactivación sin perder asignaciones y revisión de ediciones concurrentes. Búsqueda de nombre, descripción y todas las categorías con/sin tildes, antes de paginar. Demos clasificadas solo en desarrollo, conservando entrenamientos y seguimientos. | `docs/PROGRAMAS_GUIADOS.md` |
| TRN-006 | 2026-10-19 | Panel profesional y calidad visual | Acordada; implementación pendiente | Javier confirma crear un panel profesional reutilizando las herramientas existentes y exige un acabado visual especialmente cuidado. Identidad, tema y componentes se comparten; distribución profesional y navegación se adaptan a sus tareas. Se propone revisar primero clientes y ficha con sus estados y tamaños antes de ampliar pantallas. No hay aún aplicación, maquetas ni despliegue profesional. | `docs/TRAINER_APP.md`, `docs/PRODUCT.md` |
| TRN-004 | 2026-10-18; confirmada y ampliada 2026-10-19 | Paquetes profesionales y acceso del cliente | Modelo por capacidad y acceso del cliente incluidos confirmados; detalle pendiente | Javier confirma paquetes según número de clientes y que paga el entrenador: su cliente usa la app actual sin otra suscripción de EntrenaOP obligatoria para recibir, consultar y realizar el entrenamiento y registrar/consultar resultados. Cuotas Free y Pro individual no deben bloquear ese recorrido. Precios y cantidades aportados son ejemplos. El vínculo se mantiene separado del paquete y la capacidad se comprueba en servidor; el acceso incluido requiere autorización propia. Quedan por decidir cómputo, tramos, funciones adicionales o equivalencia con todo Pro, convivencia con Pro previo y efectos de reducción/caducidad. No se implementan aún cobros ni permisos profesionales. | `docs/PRODUCT.md`, `docs/TRAINER_APP.md` |
| TRN-003 | 2026-10-18; aclarada 2026-10-19 | Base compartida del espacio profesional | Reutilización acordada; propuesta técnica documentada, implementación pendiente | Javier confirma reutilizar las herramientas existentes y evitar duplicar ADMIN para crear el espacio de entrenadores. Modelos, validaciones, componentes y creadores comunes deben tener una implementación compartida; navegación, persistencia y permisos mantienen el contexto de cada aplicación. La separación en trainer_app, las extracciones concretas y la primera versión siguen siendo propuestas; no se exige terminar toda futura función administrativa. Se documentan las dependencias observadas y un recorrido inicial revisable, sin implementar relaciones, permisos ni algoritmo profesional. | `docs/ARCHITECTURE.md`, `docs/TRAINER_APP.md` |
| TRN-001 | 2026-10-18 | Administración y espacio profesional | Acordada; producto profesional pendiente de implementación | Javier distingue su administración general de cuentas, contenido oficial y accesos comerciales del trabajo privado de cada entrenador. El entrenador gestiona sus clientes y crea sesiones y programas privados para ellos, sin modificar contenido oficial ni acceder a cuentas ajenas o funciones internas. La administración prevista incluye consultar el estado comercial del entrenador y conceder acceso profesional gratuito; no implica consultar por defecto sus prescripciones privadas. Pro del deportista y acceso profesional son derechos distintos. Se conserva COM-017: editar contenido no permite gestionar cuentas. | `docs/PRODUCT.md` |
| TRN-002 | 2026-10-18 | Algoritmo, preparaciones y aplicación profesional | Pendiente | Javier plantea aprovechar el algoritmo para clientes y deja abierta la creación o reutilización de preparaciones por entrenadores. Falta acordar alcance deportivo, revisión del entrenador, convivencia con ajustes manuales y derechos comerciales del cliente. La aplicación profesional separada dentro del mismo repositorio sigue siendo una recomendación, sin decisión definitiva ni implementación. | `docs/PRODUCT.md`, `docs/ARCHITECTURE.md` |
| PRG-006 | 2026-10-18 | Igualdad visual de tarjetas | Implementada y verificada; aceptación móvil pendiente | Javier muestra que Preparaciones y Programas siguen teniendo proporciones distintas pese al componente compartido. Se elimina la variante cuadrada de EntrenaProgramCard y el selector de ADMIN: un único formato compacto, con la altura determinada por el contenido y sin espacio expansible bajo el título. Inicio y Biblioteca mantienen 250 px de ancho; carrusel, fotos, encuadres, sesiones y ejecutores se conservan. Sustituye el formato cuadrado de PRG-003/004. Ampliación del 20/10: Javier pide el mismo formato y tamaño visual para Añadir programa, Preparaciones y el programa iniciado. La implementación reserva dos líneas de título con el escalado del sistema, sin fijar la altura ni alterar las tarjetas con programa; la comparación de dimensiones se verifica también en Inicio completo. | `docs/PROGRAMAS_GUIADOS.md`, `docs/PRODUCT.md` |
| PRG-005 | 2026-10-18 | Abandono de programas | Implementado y verificado en desarrollo; aceptación móvil pendiente | Javier pide poder dejar de usar un programa. La ficha ofrece Dejar programa con confirmación, conserva seguimiento/resultados y lo retira de Inicio y Programas iniciados. Abandonar se distingue de completar; volver a iniciar una publicación crea un seguimiento desde la primera fase. Una sesión en curso debe terminarse o abandonarse en el ejecutor existente. Propiedad, reintentos y coordinación con el inicio se validan en servidor. | `docs/PROGRAMAS_GUIADOS.md`, `docs/PRODUCT.md` |
| PRG-004 | 2026-10-18 | Tarjeta y portadas compartidas | Implementado y verificado en desarrollo; aceptación en dispositivos pendiente | Javier confirma una tarjeta común de Preparaciones y Programas para Inicio/Biblioteca, retirando las composiciones duplicadas y conservando las tarjetas de sesiones. ADMIN reutiliza editor, optimización, encuadres y almacenamiento, con guardado administrativo por recurso. La portada guiada es común a las versiones de una familia y se mantiene fuera de la receta deportiva; cambiarla no altera sesiones ni resultados. El catálogo ofrece Portada sin crear revisión. RLS, revisión y limpieza de archivos vigentes comprobadas. | `docs/PROGRAMAS_GUIADOS.md`, `docs/PRODUCT.md` |
| PRG-003 | 2026-10-18 | Tarjetas de programas en Inicio | Implementado y verificado en Flutter; aceptación móvil pendiente | Javier confirma tarjetas cuadradas acordes con Preparaciones, desplazamiento lateral en una fila y sección debajo de Preparaciones. Sin programas iniciados se ofrece Añadir programa; esta tarjeta y Añadir en la cabecera abren Biblioteca en Programas. Se conservan seguimiento, límite de tres, estados de error/carga, agenda e historial. | `docs/PROGRAMAS_GUIADOS.md`, `docs/PRODUCT.md` |
| PRG-002 | 2026-10-18 | Nombres de programas e Inicio | Implementado y verificado en Flutter; aceptación móvil pendiente | Javier confirma Rutinas para el filtro, Rutina para la tarjeta y Por fases para la otra modalidad. Mantiene Iniciar programa como paso explícito para ambas y el acceso desde Inicio/Hoy a los programas iniciados. Se muestran los tres últimos seguimientos propios sin completar con su fase y acceso a la ficha. El paginador de Biblioteca se oculta cuando solo existe una página y conserva el regreso desde la última. Se mantienen identificadores, versiones, agenda, ejecutores y permisos. | `docs/PROGRAMAS_GUIADOS.md`, `docs/PRODUCT.md` |
| PRG-001 | 2026-10-17 | Programas guiados oficiales | Autoría y recorrido implementados y verificados en desarrollo; demos publicadas para aceptación física pendiente | Javier confirma un creador común con elección guía repetible/fases, calentamientos reutilizables opcionales y descansos configurables por el autor. Los dos bloques incorporan autoría versionada, Biblioteca paginada, seguimiento, confirmación de fases, repetición e inicio idempotente con los ejecutores existentes. El usuario registra resultados reales y confirma el avance; no progresa por calendario ni se activa el motor adaptativo. Conserva las preparaciones y colecciones anteriores. Javier solicita y autoriza dos demos solo en desarrollo: guía de empuje/tirón/pierna y dominadas en tres fases, tres sesiones por programa. Sin cambios en producción. | `docs/PROGRAMAS_GUIADOS.md`, `docs/PRODUCT.md` |
| PLAN-026 | 2026-10-16 | Selección y progresión de carrera | Implementada y verificada en desarrollo; aceptación física pendiente | Javier autoriza aprovechar el catálogo activo con progresión por ejecuciones compatibles y propósito deportivo, sin variedad arbitraria. V6 revisa parciales reales ante un ancla nueva, prioriza dosis antes del antiguo bonus de velocidad por meta, conserva calidad conocida al ampliar frecuencia, busca huecos completos y refuerza S al aproximarse la prueba. Un control no consume la práctica que sustituye. Mantiene versiones previas y semanas publicadas; el mismo caso combinado de seis meses y las regresiones quedan contrastados. | `docs/MOTOR_CARRERA_2K_V6.md` |
| STR-041 | 2026-10-16 | Controles automáticos por necesidad | Implementada y verificada en desarrollo; aceptación física pendiente | Javier autoriza cerrar la programación y reutilización de controles según fase, evolución y tiempo hasta el examen, sustituyendo trabajo y respetando recuperación, sin una cadencia fija de máximos. Carrera se inspecciona para explicar repetición y catálogo, sin cambiar su programación ordinaria. Los controles de entrenamiento conservan protocolo, procedencia y correcciones; no crean evaluaciones oficiales ni garantizan metas. | `docs/PROGRAMA_ADAPTATIVO.md`, `docs/CONTROLES_ADAPTATIVOS.md`, `docs/audits/VARIEDAD_CARRERA_2026_10_16.md` |
| STR-040 | 2026-10-16 | Continuidad por movimiento y revisión del repertorio | Implementada y verificada en desarrollo; aceptación física pendiente | Javier autoriza corregir el bloqueo regional de flexiones, conservar trabajo compatible de plancha al cambiar de fase y adaptar el margen de carrera desde rodajes observados, revisando metas y controles y repitiendo el mismo caso de seis meses sin forzar resultados. Retira dead bug de la selección automática; se conserva catálogo/historial y la plancha alta usa una entrada propia por duración y RPE. Las alternativas propuestas se revisan por función y protocolo, sin declararlas equivalentes. | `docs/PROGRAMA_ADAPTATIVO.md`, `docs/CATALOGO_ACTIVO_RENDIMIENTO.md` |
| STR-039 | 2026-10-16 | Entrada autónoma de accesorios | Implementada y verificada en desarrollo; aceptación física pendiente | Javier autoriza que el motor elija un apoyo pertinente, reutilice registros propios compatibles y, si faltan datos, introduzca una práctica guiada opcional dentro del tiempo de la sesión. No se calibra toda la biblioteca ni se inventan kilos o resultados. La práctica pendiente se distingue de una referencia acreditada; la publicación y el registro conservan trazabilidad y los históricos. Carrera v5 conserva sus reglas. | `docs/PROGRAMA_ADAPTATIVO.md` |
| STR-038 | 2026-10-16 | Frecuencia por estímulo y apoyos reales | Implementada y verificada en desarrollo; aceptación móvil pendiente | Javier autoriza retirar el techo universal sin sustituirlo por otro máximo fijo. La frecuencia depende de trabajo acreditado, dosis practicable, fase, recuperación y calendario conjunto con carrera. Se conserva dosis por exposición para intentos indivisibles, progresión de dosis cuando otra exposición no cabe y referencias propias de accesorios. Se corrigen los bloqueos reproducidos de alta y selección de apoyos. Carrera v5 e históricos conservados. | `docs/PROGRAMA_ADAPTATIVO.md` |
| STR-037 | 2026-10-16 | Frecuencia y datos observados | Implementada y verificada en desarrollo; aceptación móvil pendiente | Javier autoriza completar la frecuencia autónoma y simplificar la disponibilidad sin forzar días ni cambiar carrera v5. Rendimiento v4 amplía v3 con redistribución de una a dos exposiciones desde respuestas comparables, conserva la frecuencia entregada y recupera una dosis completa si no caben dos. La carga registrada precarga las semanas recientes sin renovar salud ni convertir ausencia de datos en inactividad. Máximo de días/duración, calendario confirmable y excepciones comparten el contexto existente. No se amplían sesiones base ni se promete frecuencia universal para otras estrategias. | `docs/PROGRAMA_ADAPTATIVO.md` |
| STR-036 | 2026-10-16 | Evidencia y coordinación adaptativa | Implementada y verificada en desarrollo; aceptación móvil pendiente | Javier autoriza reproducir su programa y corregir el diagnóstico de Astra sin forzar cinco días ni ampliar sesiones. Se distinguen tiempo/dificultad, abandono por bloque y realización/recepción/agenda; se comprueba el coste compartido exacto, carga máxima compatible con RIR y paridad de REPS_IN_TIME. Históricos y decisiones publicadas se conservan. | `docs/PROGRAMA_ADAPTATIVO.md`, `docs/AUDITORIA_ADAPTATIVA_2026_10_16.md` |
| STR-035 | 2026-10-16 | RIR entero y pertinencia por tarea | Implementada mediante UI-048; aceptación física pendiente | Javier confirma RIR enteros de 0 a 10 y ausencia explícita cuando no sabe estimarlo. RIR cero no equivale a ausencia. La corrección de sujeciones por duración se encarga al chat del ejecutor: no corresponde RIR ni su conversión automática a segundos/RPE. La existencia de un reloj no excluye por sí sola RIR en trabajo dinámico por repeticiones. Se conservan históricos/borradores decimales y reglas del motor; cualquier cambio deportivo adicional requiere explicación y verificación. La revisión posterior de los motores se mantiene separada de esta corrección. Amplía STR-034, que solo cubría RPE. | `docs/SESSION_CONTROLS_2026_10_08.md` |
| UI-050 | 2026-10-18 | Tarjeta compacta y portada limpia | Implementada y comprobada en web; aceptación física pendiente | Javier descarta UI-049 y pide conservar la estética anterior con una ampliación discreta y encuadre como ADMIN. Se restaura la fila original, sin foto apilada; miniatura de 80×60 px con BoxFit.cover y radio de 10 px. Javier pide después retirar la descripción del listado y ajustar la tarjeta a la foto: nombre y acceso, margen vertical de 10 px y descripción completa solo en el detalle. En la ficha, Play transparente en la esquina inferior derecha, sin texto visible ni oscurecimiento global. Toda la portada sigue siendo pulsable y mantiene etiquetas accesibles, carga, reintento y reproducción bajo demanda. No cambia ADMIN, imágenes guardadas, audio, datos ni permisos. | `docs/VISUAL_DESIGN.md`, `docs/VIDEOS.md`, `docs/PRODUCT.md` |
| UI-049 | 2026-10-18 | Portadas legibles en listas de ejercicios | Descartada por Javier; sustituida por UI-050 | Javier confirma usar en la app la portada elegida en ADMIN y pide ampliar su miniatura. Listas oficiales y personales pasan de 72×72 a 128×96 px, conservando la imagen completa. Si el ancho útil es menor de 300 px o el texto supera 1,5×, la foto se coloca sobre el contenido a ancho disponible en 16:9. Mismos datos, foto, navegación y permisos; sin descargas de vídeo. La portada guardada de las flexiones se comprueba en web a 390 px. Pruebas existentes de imagen compartida, fallo, listado y 320 px con texto doble correctas. | `docs/VISUAL_DESIGN.md`, `docs/PRODUCT.md` |
| UI-048 | 2026-10-16 | RIR entero y esfuerzo según tarea | Implementada y validada; aceptación física pendiente | Javier amplía el criterio de enteros a RIR 0–10 con «No lo sé» como ausencia distinta de cero. Editor personal/ADMIN, calibración, rendimiento, entrenamiento y corrección comparten el selector existente. Una regla de dominio admite RIR en repeticiones de trabajo, incluidas REPS_IN_TIME; las sujeciones, carrera, distancias y prácticas no lo heredan del reloj o de un objetivo antiguo. Publicar nuevas prescripciones genéricas omite RIR incompatible y el ejecutor no envía nuevos registros de RIR para duración. Históricos y borradores decimales se conservan; corregir otro campo no elimina ni redondea datos antiguos. No se convierte RIR en segundos ni automáticamente en RPE. Se mantienen tipos, esquema, umbrales y reglas de adaptación. | `docs/SESSION_CONTROLS_2026_10_08.md`, `docs/CONTRATO_FUERZA_RENDIMIENTO_V1.md`, `docs/VISUAL_DESIGN.md` |
| STR-034 | 2026-10-16 | Registro del esfuerzo percibido | Implementada en ejecutor mediante UI-047; aceptación física pendiente | Javier confirma que el usuario registre RPE enteros del 1 al 10, también por serie o tramo, sin opciones de medios puntos. El cambio se implementa en las pantallas de entrenamiento mediante UI-047, reutilizando los controles existentes; no modifica el algoritmo ni los resultados anteriores. El acuerdo se refiere a RPE, sin ampliar el alcance a RIR. | `docs/SESSION_CONTROLS_2026_10_08.md` |
| UI-047 | 2026-10-16 | RPE real entero y repetición de sesiones | Implementada; repetición física del incidente EMOM pendiente | Javier aprueba elegir RPE del 1 al 10 en enteros en entrenamiento, rendimiento y corrección del historial. Los datos antiguos y borradores con decimales se conservan hasta que el usuario cambie expresamente ese RPE; no se alteran RIR, prescripciones, tipos, umbrales ni motores. Se reutiliza el selector de esfuerzo existente. El cierre confirmado o encolado se proyecta sin depender de otra lectura ni de limpieza/contador de cola, y una sesión cerrada no se reenvía. Antes de iniciar otra ejecución se sincroniza la cola de la cuenta para no retomar un cierre pendiente como sesión activa. Se reproducen y cubren esos fallos técnicos; no se atribuye todavía el incidente intermitente de Javier a una causa exacta. | `docs/VISUAL_DESIGN.md`, `docs/ARCHITECTURE.md` |
| UI-046 | 2026-10-16 | AMRAP como circuito y contador opcional de vueltas | Implementada; guardado verificado en desarrollo, repetición física pendiente | Javier descarta tocar el móvil por ejercicio y aprueba ver la secuencia completa con fotos, sumar/restar vueltas opcionalmente y revisar el resultado al terminar. Se reutiliza la ficha de consulta, se separan borrador, persistencia y widgets, y se agrupan los registros por bloque. El parcial identifica el ejercicio donde se termina y admite cero para conservar los anteriores completos. Guardar no depende de una recarga posterior ni de limpiar el reloj; los errores remotos mantienen una referencia y los reintentos idénticos no duplican el agregado. El resultado confirmado sigue siendo inmutable. Javier pide compactar las tarjetas sin perder los objetivos y destacar Terminar AMRAP: miniaturas de 56 px, altura según texto, cierre como botón principal y suma de vueltas secundaria. Después corrige el balance: reloj más grande, cierre de tamaño moderado y mismos datos legibles. Javier aporta después el código 23514: se reproduce la restricción de fuente de las filas completadas, omitida en el primer banco aislado. Una segunda migración declara la fuente manual sin inventar marcas individuales y pasa el caso 13/30 con las restricciones de carrera/rendimiento. Con la integración Supabase conectada se aplican ambas migraciones a entrenaop-dev; el historial local se alinea con los identificadores generados por el servidor. Pasan las pruebas SQL con ROLLBACK, también cuatro vueltas sin parcial, sin dejar usuarios o plantillas ficticios. Falta repetir el guardado físico posterior a la aplicación. | `docs/VISUAL_DESIGN.md`, `docs/ARCHITECTURE.md` |
| UI-045 | 2026-10-16 | Recortes de Preparación y Guardar en Evolución | Instalada en iPhone Dev; confirmación visual pendiente | Javier aclara mediante dos capturas que UI-044 dejó sin corregir la etiqueta Preparación y el botón Guardar recortados. El panel reserva margen para la etiqueta flotante y el calendario tiene un tema local con cabecera que cabe en su alto reservado y acciones separadas. Se conservan selección, entrada manual, cancelación y aplicación de fechas. La verificación incluye recorte real y fechas elegidas completas con áreas seguras y texto ampliado. | `docs/VISUAL_DESIGN.md` |
| UI-044 | 2026-10-16 | Evolución: calendario en castellano y filtros estables | Corregida y reproducida en pruebas; repetición física pendiente | Javier aporta una grabación con el calendario en inglés y una pantalla gris al aplicar fechas. Se configura castellano para los controles oficiales de Flutter, usando la dependencia del SDK ya resuelta. Otros historiales y Filtrar historial tienen claves propias de almacenamiento; los filtros conservan su identidad durante la carga para no mezclar apertura con posición de scroll ni colapsarse. Se conservan consultas, fechas, vacíos y reintentos existentes. | `docs/VISUAL_DESIGN.md` |
| UI-043 | 2026-10-16 | Deslizar semanas, Biblioteca ajustada y fotos en listas | Implementada; aceptación física pendiente | Javier aporta tres vídeos y una captura: Mi semana solo cambia con flechas, las dos tarjetas de cada pestaña de Biblioteca requieren bajar y la foto personal solo aparece en el detalle. Se añade deslizamiento horizontal entre semanas mediante la acción existente; los siete días se distribuyen sin desplazamiento horizontal competidor. Biblioteca compacta cabecera y textos, reparte el alto útil entre ambas tarjetas y conserva scroll solo cuando el contenido accesible realmente no cabe. Las listas oficiales/personales usan la foto existente con fallback; Mis sesiones dice Ver las mías y ejercicios conserva Ver los míos. Cambio de presentación, sin consultas, datos, permisos ni reglas nuevas. | `docs/VISUAL_DESIGN.md` |
| UI-042 | 2026-10-16 | Calentamiento, estados del reloj y teclado al reiniciar | Corregida en presentación; repetición física pendiente | Javier observa controles cortados en la preparación del calentamiento de carrera/fuerza y teclado heredado al reiniciar el programa. El reloj compacto reserva su línea de estado para evitar saltos; las indicaciones largas se resumen en dos líneas y se consultan completas en el panel compartido. El diálogo de ensayos usa un único desplazamiento y separa el campo de las acciones; cerrar, confirmar, Hecho y cambiar de paso retiran foco y teclado nativo. Se aplica también al reinicio de planificación de carrera. No cambia la operación de reinicio, las confirmaciones, temporizadores, dominio ni datos. | `docs/VISUAL_DESIGN.md` |
| UI-041 | 2026-10-16 | Aprovechar el alto de la pantalla de entrenamiento | Implementada; aceptación física pendiente | Javier señala en iPhone 12 que sobra espacio bajo el reloj y la foto es pequeña. La foto deja de tener 110/140 px fijos y ocupa el alto libre real tras reservar textos, campos, reloj y acciones. En pantallas más altas crece la imagen; teclado, títulos largos y texto ampliado conservan el desplazamiento. La foto se muestra completa y el panel de técnica sigue compartido. Cambio solo de presentación, sin alterar registro, temporizadores ni capas de dominio/datos. | `docs/VISUAL_DESIGN.md` |
| UI-040 | 2026-10-15 | Implementación de la pantalla de entrenamiento | Implementada y verificada; aceptación móvil pendiente | Javier autoriza implementar la propuesta, confirma conservar el reinicio del reloj y exige Clean Architecture con componentes fáciles de sustituir. Se separan distribución, entrada de serie, campos, esfuerzo, técnica y registros; la ficha se comparte con biblioteca y es de consulta en sesión. Las series ordinarias pueden terminar con datos pendientes locales; su confirmación usa el registro existente. Los retoques de resultados enviados se conservan localmente y se consolidan al cerrar mediante el corrector existente, sin cambiar límites ni SQL. Análisis limpio, 811 pruebas raíz correctas con la omisión existente, compilación web y cuatro escenarios de capturas revisados. Sin instalación móvil ni cambios de producción. | `docs/VISUAL_DESIGN.md`, `docs/ARCHITECTURE.md` |
| UI-039 | 2026-10-15 | Descanso y registro durante una sesión | Dirección de diseño aceptada; detalle e implementación pendientes | Ante la propuesta de terminar la serie, comenzar el descanso y completar/corregir datos durante ese tiempo, Javier acepta que puede ser una opción y reafirma que los datos deben poder modificarse. Se toma como dirección de diseño, sin dar por cerrado el contrato: faltan persistencia y recuperación de pendientes, confirmación de resultados, tratamiento de ediciones frente al corrector del historial y adaptación a formatos. Concreta el flujo pendiente en UI-037/038, sin autorizar avance automático ni acreditar implementación. | `docs/VISUAL_DESIGN.md` |
| UI-038 | 2026-10-15 | Nombre y distribución de la pantalla de entrenamiento | Base visual acordada; implementación pendiente | Javier aprueba «pantalla de entrenamiento» como nombre de trabajo y «Entrenamiento en curso» en la app. Aprueba el esquema con cabecera/progreso compactos, ejercicio y posición, imagen visible, acceso a técnica, objetivo, indicación específica si existe, resultado compacto y Guardar serie fijo abajo. Confirma también el panel y la distinción entre corregir resultados y editar el ejercicio de UI-037. Faltan dimensiones finales, adaptación por formato y reglas para avanzar con datos pendientes; esta aprobación no implementa ni define esas transiciones. | `docs/VISUAL_DESIGN.md` |
| UI-037 | 2026-10-15 | Ficha de ejercicio durante el entrenamiento y corrección del registro | Dirección acordada; integración y flujo pendientes | Javier confirma con una captura que le gusta la ficha actual como panel inferior, sin ocupar toda la pantalla; desde la sesión será solo de consulta, incluso para ejercicios propios. Editar corresponde a ejercicios del usuario desde la biblioteca; el vídeo sigue pendiente de resolver. Quiere registrar al momento y completar/corregir después para evitar resultados erróneos. No se acuerda todavía avanzar con campos pendientes, iniciar el descanso antes del guardado ni una transición automática. No hay cambios funcionales en esta revisión. | `docs/VISUAL_DESIGN.md` |

| DEV-004 | 2026-10-15 | Unificación de ramas y sincronización entre equipos | Integrada y verificada | Javier pide cotejar main y las ramas, recuperar cambios únicos y evitar más ramas de trabajo. Las tres ramas de carrera/FAS/pagos ya eran ancestros; Biblioteca se integra con los botones y las correcciones recientes de ritmos. El prototipo fase1 se incorpora solo como historia, conservando su commit y sin reactivar código heredado. Se corrige la colisión documental UI-032/033: Biblioteca pasa a UI-035 y botones a UI-036. Se conserva el historial sin reescrituras y todas las cabeceras revisadas quedan como ancestros de main. AGENTS fija main como punto único de actualización, salvo petición expresa de otra rama. | `docs/audits/branches-2026-10-15.md`, `docs/CLOUD_DEVELOPMENT.md` |
| UI-034 | 2026-10-15 | Series originales y ampliaciones solo en Carreras | Implementada y verificada; aceptación en dispositivo pendiente | Javier rechaza los selectores de unidades y cálculo en Series y pide recuperar su comportamiento original: ritmo indicado, metros enteros entre 1 y 2.000, atajos previos, parciales y tiempo de la serie. Las distancias largas, m/km y cálculo inverso quedan exclusivamente en Carreras. Cada grupo conserva su distancia, ritmo y parcial al cambiar; Series sigue abriendo con 400 m a 3:40/km. Corrige el alcance de UI-032/033 sin cambiar el cálculo compartido de dominio. Análisis limpio, 37 pruebas específicas y 831 de raíz correctas con la omisión web existente; capturas de Series y Carreras revisadas en 390 px y 320 px con texto al doble. | `docs/VISUAL_DESIGN.md` |
| UI-033 | 2026-10-15 | Calculadora de ritmos: tiempo objetivo | Implementada; alcance limitado a Carreras por UI-034 | Javier aprueba dos modos excluyentes: Calcular tiempo (inicial, distancia y ritmo) y Calcular ritmo (distancia y tiempo objetivo). Un solo campo de ritmo/tiempo visible y resultado complementario destacado. Se conservan borradores, distancias, unidades y parciales; se admiten horas. El cálculo inverso mantiene la precisión del ritmo en dominio y reparte los parciales desde el tiempo objetivo exacto, mostrando aproximación cuando se redondea el ritmo. Análisis limpio, 36 pruebas específicas y 830 de raíz correctas con la omisión web existente; capturas de widgets reales revisadas en 390 px y 320 px con texto al doble. Sin nuevas dependencias, SQL ni producción. | `docs/VISUAL_DESIGN.md` |
| UI-032 | 2026-10-15 | Calculadora de ritmos: series y carreras | Implementada; Javier confirma los grupos tras actualizar desde Windows | Javier aprueba conservar entrada libre y atajos, con grupos Series/Carreras y Series inicial. Se añaden 5 km, 10 km, media maratón de 21,0975 km y maratón de 42,195 km; entrada en m/km, parciales por kilómetro para distancias largas y opción cada 5 km, tiempos en horas cuando corresponda. Se mantiene el ejemplo inicial de 400 m y no se convierte la herramienta en un predictor de rendimiento. Clean Architecture conservada: dominio independiente de Flutter, entrada y formato en presentación. Análisis limpio, 22 pruebas específicas y 816 de raíz correctas con la omisión web existente; capturas de widgets reales revisadas en 390 px y 320 px con texto al doble. Sin dependencias nuevas, SQL ni producción. | `docs/VISUAL_DESIGN.md` |
| DEV-003 | 2026-10-14 | Entorno de desarrollo cloud | Preparado y publicado; primer trabajo posterior verificado | Javier autoriza preparar EntrenaOP Dev, privado y limitado a jchjdev/entrenaop, con Flutter 3.47.5/Dart 3.13.4 y lockfiles existentes. Tres análisis limpios, 799 pruebas de app, 109 de admin y nueve del editor correctas, con las dos omisiones preexistentes y código 0 en los seis checks. Instalación completa y repetida sin cambiar archivos versionados; la interfaz confirma Publicado y Solo yo. No se actualizan paquetes ni se toca producción. El 15/10 el primer trabajo posterior encuentra el SDK previsto y valida UI-032 con análisis limpio y 816 pruebas de app correctas. El Mac conserva las comprobaciones de iPhone y DEV-002 sigue vigente; no se declara todavía una migración completa del desarrollo a la nube. | `docs/CLOUD_DEVELOPMENT.md` |
| COM-020 | 2026-10-20 | Perder Pro exige elegir un único programa | Corregida, verificada y aceptada por Javier en el recorrido Pro → Free | Javier rechaza conservar varios programas utilizables tras perder Pro y aclara que afecta a cualquier cantidad superior a uno. Se exige elegir cuál mantener antes de iniciar entrenamientos nuevos o avanzar de fase; la elección pausa los demás conservando seguimiento, fase e historial. Se permite terminar sesiones ya abiertas; no se pausa un programa con ejecución en curso. El servidor consulta derechos vigentes en cada operación, sin depender del cliente ni de un cron. Cancelar renovación conserva Pro hasta su vencimiento. Sustituye la excepción de continuidad de COM-019; catálogo, sesiones oficiales sueltas y cuotas 8/4 siguen independientes. Análisis limpio, 1.106 pruebas raíz correctas con una omisión previa, seis SQL con ROLLBACK y 169 migraciones coincidentes en Dev. Umbral de dos, caso de tres, selección, sesiones abiertas, permisos y renovación durante el diálogo comprobados; texto 1×/2× a 320 px. Javier confirma después que funciona Pro con dos programas → retirar Pro → elegir uno → otro pausado: aceptación manual completada. El ensayo realmente concurrente sigue pendiente. Producción sin cambios. | `docs/PROGRAMAS_GUIADOS.md`, `docs/PRO_LAUNCH.md`, `docs/PRODUCT.md`, `docs/ARCHITECTURE.md` |
| COM-019 | 2026-10-20 | Un programa guiado activo en Free y pausa reversible | Implementada y verificada en Dev; aceptación móvil pendiente | Javier prefiere una plaza Free, acepta alternar conservando el progreso y pide implementar esta parte ahora. Free permite activar un programa guiado; Pro admite varios sin esta cuota. Pausar libera la plaza y retomar conserva seguimiento, fase y resultados; no hay penalización ni límite de alternancias. La cuota se comprueba en servidor al iniciar o reanudar, con invitación contextual a Pro. El catálogo y las sesiones oficiales sueltas permanecen disponibles; no consumen las cuotas personales 8/4. La excepción inicial para programas ya activos al introducir el límite o caducar Pro queda revocada por COM-020. Dejar sigue siendo distinto de pausar y reiniciar sigue comenzando desde cero. Análisis limpio, 1.101 pruebas raíz correctas con una omisión previa, seis SQL con ROLLBACK y 168 migraciones coincidentes tras aplicarla solo en Dev. Interfaz comprobada a 320 px con texto 1×/2×; sin móvil conectado ni ensayo de activaciones realmente concurrentes. Esta entrega no cierra compras ni acredita sandboxes nativos. | `docs/PROGRAMAS_GUIADOS.md`, `docs/PRO_LAUNCH.md`, `docs/PRODUCT.md`, `docs/ARCHITECTURE.md` |
| COM-018 | 2026-10-13 | Confirmación tardía y periodo de pruebas | Corregido, probado e instalado en Android Dev; repetición física pendiente | Javier prueba anual desde Free: queda en oferta y restaurar muestra Pro con fecha del día siguiente. Se acredita INITIAL_PURCHASE de anual en Dev; la consulta final tiene Pro RevenueCat, SANDBOX y vigencia de una hora, propia del periodo acelerado Test Store. No se conserva la respuesta inicial, por lo que su retraso es una explicación compatible con el código y no una traza confirmada. La compra comprobaba una sola vez: ahora admite tres confirmaciones de servidor, separadas seis segundos y limitadas a doce segundos por respuesta, sin recomprar ni conceder acceso local. Identidad y estado pendiente se conservan. La pantalla muestra hora local y explica Pro completo con calendario de prueba. Análisis limpio, 45 pruebas Pro y 776 raíz correctas con la omisión web existente; APK debug Dev compilada e instalada por reemplazo a las 23:11, capturas revisadas. La anual actual se conserva; repetir la confirmación tardía en móvil actualizado, tiendas reales y cierre de Free/Pro siguen pendientes. | `docs/PRO_LAUNCH.md`, `tools/payments_dev/README.md` |
| COM-017 | 2026-10-13 | Directorio de cuentas y responsable único | Implementado y configurado exclusivamente en Dev | Javier pide una lista sin tener que recordar correos y confirma que solo él administrará cuentas; conserva la ficha de COM-016 al pulsar una fila. Se muestra correo, Free/Pro y origen gratuito/suscripción, con búsqueda parcial y páginas de 25 mediante cursor. commercial_access_settings fija un único account_manager_user_id por operación de confianza; can_manage_pro_accounts exige además is_admin. Se protegen lista, ficha, concesiones y RPC antiguas; editar contenido no permite administrar cuentas. Dev asigna la cuenta administrativa existente de Javier, sin cambiar suscripciones ni regalar Pro a otras cuentas. Análisis limpio, 108 pruebas admin y 770 raíz correctas con sus omisiones existentes, compilación web y capturas de listado/ficha en escritorio y móvil revisadas. SQL transaccional y 141 migraciones coincidentes en Dev. Producción y el cierre de Free/Pro siguen pendientes. | `docs/PRO_LAUNCH.md`, `admin_app/README.md` |
| COM-016 | 2026-10-13 | Pro gratuito administrado por Javier | Implementado y habilitado en Dev; producción pendiente | Javier autoriza hacer real Pro gratis para familiares, pareja y beta testers desde su admin. Cuentas y Pro busca por correo, distingue regalo y compra, y concede acceso temporal o sin fecha final con motivo y confirmación. Las RPC comprueban permiso administrativo y habilitación de servidor; la tabla privada conserva actor y auditoría. Retirar acceso gratuito incluye las concesiones manuales anteriores de Dev y preserva compras vigentes, recursos e historial. Solo administrative_gift acepta fecha final nula en Flutter; las betas anteriores requieren actualizarse. Análisis limpio, 770 pruebas raíz y 98 admin correctas con sus omisiones existentes, capturas revisadas y pruebas SQL de regalos/cuotas/conciliación con ROLLBACK. Dev tiene 140 migraciones coincidentes y gestión habilitada; ninguna cuenta real recibe regalos durante la implementación. No se modifica producción ni se utiliza Grant de RevenueCat. Free/Pro sigue abierto para aceptación móvil y tiendas. | `docs/PRO_LAUNCH.md` |
| COM-015 | 2026-10-13 | Compra física y retorno a Mi plan | Compra mensual acreditada en servidor; regresión de navegación corregida y comprobada | Javier prueba los tres botones de Test Store en Android físico; la cuenta secundaria pasa a Pro por RevenueCat y se recibe INITIAL_PURCHASE. La principal conserva su Pro manual y su compra anterior recibe RENEWAL y EXPIRATION. El inglés pertenece al diálogo de pruebas del SDK. Javier aporta la aserción de claves duplicadas y concreta que ocurre al pulsar Ir a Mi plan desde Mi suscripción. Una prueba reproduce el mismo fallo: push apilaba otro StatefulShellRoute. Ese acceso usa ahora go para volver a la navegación principal, conservando la separación entre permisos y suscripción. Dos regresiones comprueban retorno desde Mi suscripción y compra confirmada → Ya tienes Pro → Mi plan. Análisis limpio, 37 pruebas Pro y 768 de raíz correctas con la omisión web existente. La repetición del retorno en el móvil con el arreglo, restauración y respuestas visibles de error/cancelación siguen pendientes; no se habilitan ventas ni se cierra Free/Pro. | `docs/PRO_LAUNCH.md`, `tools/payments_dev/README.md` |
| COM-014 | 2026-10-13 | Conexión de compras de prueba a Dev | Desplegada y verificada entre proveedor y servidor; aceptación móvil pendiente | Javier autoriza revisar/crear la clave privada del proyecto EntrenaOP y conectar exclusivamente Supabase Dev: migración, dos funciones y webhook. Los secretos se transfieren directamente al servidor sin copia local; la sesión OAuth aprobada permanece local. Dev habilita SANDBOX y el webhook filtra Test Store, Sandbox only y todos los eventos. TEST responde 200 y ambas funciones rechazan llamadas sin autorización con 401. Una compra mensual simulada con el CLI oficial para la cuenta principal de pruebas genera INITIAL_PURCHASE y el servidor consulta al proveedor y guarda Pro canónico de Test Store; su concesión manual se conserva y la secundaria sigue Free. Las 139 migraciones coinciden y las pruebas SQL de conciliación/cuotas pasan tras desplegar con ROLLBACK. Se prepara la clave pública del cliente en configuración local ignorada. No hay móvil conectado en Windows: compra/restauración desde la interfaz nativa, sandboxes reales y venta siguen pendientes. Free/Pro permanece abierto y producción no cambia. | `docs/PRO_LAUNCH.md`, `tools/payments_dev/README.md` |
| COM-013 | 2026-10-13 | Primera integración de compras de prueba | Código, SQL y catálogo EUR comprobados; conexión Dev posterior en COM-014 | Se añade el SDK oficial `purchases_flutter` 10.15.2, sin actualizar otras dependencias. Test Store solo se habilita en móvil debug de desarrollo con su clave pública; profile, web y producción conservan contratación deshabilitada. Catálogo, compra y restauración utilizan el UUID autenticado y los precios del proveedor; el SDK no concede Pro. Las funciones de servidor comprueban Auth o el Bearer del webhook, consultan el estado canónico y escriben una fuente separada de las concesiones manuales. Cancelación conserva la vigencia y la gracia solo utiliza la fecha explícita del proveedor; transferencia concilia ambas cuentas sin definir todavía la política comercial de las tiendas. La migración empieza deshabilitada y se prueba en Dev con ROLLBACK. Javier autoriza el CLI oficial y guardar su sesión local limitada al proyecto EntrenaOP. Se verifican Test Store, entitlement pro, offering default y paquetes canónicos mensual/anual; se configuran 3,99 EUR y 29,99 EUR, devueltos por el catálogo del SDK con configuración española. El auxiliar sin asociaciones queda archivado; los USD de ejemplo no son tarifas aprobadas. COM-014 verifica después la conexión del servidor. El bloque sigue abierto: aceptación móvil y sandboxes nativos pendientes. | `docs/PRO_LAUNCH.md`, `tools/payments_dev/README.md` |
| COM-012 | 2026-10-13 | Proveedor de suscripciones y continuidad de datos | Acordada; primera integración en COM-013 | Javier acepta stores + RevenueCat para suscripciones y mantener Supabase para los datos, buscando eficiencia, bajo coste inicial y crecimiento medido. RevenueCat estándar no cobra por debajo del umbral de 2.500 USD mensuales registrados; al alcanzarlo cobra el 1 % del total antes de comisiones e impuestos. Se empieza con pruebas gratuitas; Supabase Pro desde 25 USD/mes es una previsión para lanzamiento, no una contratación autorizada ahora. PostgreSQL y los contratos existentes se conservan; capacidad y consumo se comprobarán antes de dimensionar producción. La elección sustituye la recomendación pendiente del proveedor en COM-011. COM-013 concreta el código posterior; cuentas externas y cobros siguen pendientes. | `docs/PRO_LAUNCH.md` |
| COM-011 | 2026-10-13 | Preparación de la integración de compras | Preparación documentada; configuración e implementación pendientes | Javier pide preparar los pagos y confirma que tiene una cuenta Apple Developer con la membresía caducada. Se propone comenzar con un proyecto RevenueCat de desarrollo y Test Store, sin conectar tiendas todavía, y después validar sus sandboxes reales. El contrato propuesto conserva los derechos de Supabase, vincula compras al UUID de cuenta y separa compras de las concesiones administrativas de prueba. No hay proyecto externo verificado, SDK instalado, webhook desplegado ni cobros habilitados. | `docs/PRO_LAUNCH.md` |
| COM-010 | 2026-10-10; corregida 2026-10-13 | Alcance de Free/Pro y pagos | Bloque abierto; cierre provisional rechazado | Javier reserva el producto para entrenadores a otro chat y rechaza expresamente dar por cerrado Free/Pro o aplazar los pagos a otro bloque. La integración de compras pertenece al trabajo actual de este chat. Los accesos, cuotas e interfaz anteriores están implementados, pero no completan las suscripciones. La preparación técnica puede comenzar con pruebas mientras se aclaran los trámites para vender; no hay cobros reales ni validación de tiendas implementados. | `docs/PRO_LAUNCH.md`, `docs/ROADMAP.md` |
| IOS-007 | 2026-10-14 | Esquema estable para probar iPhone | Implementado; arranque nativo comprobado | Javier comunica pantalla blanca y Runner pausado. Xcode muestra Debug/JIT detenido en el breakpoint interno NOTIFY_DEBUGGER_ABOUT_RX_PAGES, después de devolver Runner a Debug. Se reinstala Release y se acredita Inicio renderizado sin depurador. El esquema compartido Runner iPhone usa Run Release sin LLDB; queda seleccionado y se verifica su compilación/instalación con cero errores. Runner conserva Debug para desarrollo y compras de prueba. Los parámetros de entorno se preparan explícitamente con Flutter; se comprueba solo APP_ENV=development. Además se corrige el umbral de texto 1,2 que apilaba FAS en ese iPhone: escala sobre fuente 16 y dos columnas por debajo de 1,6, con regresión a 1,3. Análisis limpio y 799 pruebas raíz correctas; Release Dev instalada con firma y AOT comprobados; Device Hub acredita cuatro tarjetas en dos columnas, H/M horizontales y valores completos en el iPhone físico. Sin cambios de paquetes, datos ni producción. | `docs/IOS_DEVELOPMENT.md`, `docs/VISUAL_DESIGN.md` |
| UI-036 | 2026-10-15 | Botones y decisiones de continuidad | Implementada y verificada; aceptación móvil pendiente | Javier aprueba priorizar Continuar, homogeneizar las salidas de sesión y tratar la botonería compartida. El naranja sólido distingue la acción principal; secundarios oscuros con borde neutro y destructivos con tratamiento de peligro discreto. Salida, descarte y cierre anticipado presentan Continuar primero; se retira la bandera y Salir sin guardar pasa a Descartar sesión en ejecuciones. Avisos ofrece pruebas iguales y separadas, con detalle desplegable. Formularios, recuperación de borradores y confirmaciones de borrado reutilizan el patrón; el tema lo hereda también el admin. Se conservan estados, permisos, persistencia y efectos de cada acción. | `docs/VISUAL_DESIGN.md` |
| UI-035 | 2026-10-15 | Portada de Biblioteca por pestañas | Implementada y verificada en pruebas; aceptación móvil pendiente | Javier pide Sesiones a la izquierda y Ejercicios a la derecha para cambiar de contenido sin bajar y confirma el mismo estilo de las pestañas EntrenaOP/Mis sesiones. La portada abre Sesiones y permite tocar las pestañas o deslizar lateralmente; el selector permanece visible y cada panel conserva su desplazamiento. Mantiene las colecciones oficiales/personales, los accesos de creación y la distribución adaptativa de tarjetas. Detalle y validación en el documento visual. | `docs/VISUAL_DESIGN.md` |
| UI-031 | 2026-10-14 | Agilidad en segundos y calculadora FAS en iPhone | Implementada y verificada en pruebas; aceptación física pendiente | Javier corrige UI-029: agilidad de Tropa y FAS se escribe en segundos decimales, con ejemplo 00,00, sin máscara de minutos. Se conserva el texto y el cursor al editar, los milisegundos guardados y el criterio oficial de puntuación. Javier confirma el funcionamiento pero rechaza cambiar la disposición: la calculadora conserva cuatro tarjetas en dos columnas y las unidades dentro del campo; el tamaño del valor se ajusta al ancho reservado para mostrarlo completo. Con poco ancho o texto ampliado se usa una columna. Al volver o abrir otra pantalla oculta expresamente el teclado numérico de iOS. Análisis limpio, 798 pruebas raíz correctas con la omisión web existente, compilación iOS Release Dev sin firma y tres capturas de widgets revisadas. No cambia SQL, paquetes, admin ni producción. La versión se instala por reemplazo y arranca sin depurador en Iphone-JVR; falta la confirmación física del recorrido corregido. | `docs/VISUAL_DESIGN.md`, `docs/PHYSICAL_ASSESSMENT_DOMAIN.md` |
| UI-030 | 2026-10-14 | Fotos y acción fija en vista de sesión | Implementada y verificada; aceptación móvil pendiente | Javier pide fotos junto a los ejercicios y empezar siempre visible, tomando su referencia de Calisthenia App. Se muestran miniaturas cuando existen y se conserva el orden; la acción fija reserva espacio y admite reintento sin perder el listado. El Cubit reutiliza la consulta de ejercicio y sus permisos, sin cambiar plantilla, historial ni algoritmos. Una foto tardía no duplica la navegación. Análisis limpio, 791 pruebas de raíz correctas con la omisión web existente, web compilada y capturas de distribución revisadas en móvil estrecho/texto ampliado y escritorio. Sin cambios admin, compartidos, SQL ni producción. Falta aceptación con fotos reales en dispositivos actualizados. | `docs/VISUAL_DESIGN.md`, `docs/ARCHITECTURE.md` |
| UI-029 | 2026-10-14 | Entrada uniforme de tiempos | Implementada y verificada | Javier muestra un teclado sin dos puntos en Tropa y pide revisar todos los campos de segundos. Se usa reloj 00:00 con autoformato numérico en deportista, admin y controles compartidos; las marcas precisas conservan fracciones. UI-031 exceptúa posteriormente la agilidad de Tropa y FAS, que conserva segundos decimales. La conversión de presentación mantiene segundos/milisegundos, límites y resolución existentes. No se cambian motores ni SQL. | `docs/VISUAL_DESIGN.md`, `docs/ARCHITECTURE.md` |
| UI-028 | 2026-10-10 | Barra móvil y vista de sesión dedicada | Implementada y verificada | Javier señala que Biblioteca y Evolución se tocan en su iPhone 12 y pide ocultar los accesos inferiores en la vista de sesión. La barra reserva margen y adapta solo sus etiquetas al ancho/texto ampliado, conservando nombres completos, cinco destinos, áreas táctiles y semántica. Las vistas previas de sesiones de biblioteca e inicial se abren en el navegador raíz, igual que el ejecutor, conservando URLs y retorno al origen; una entrada directa de la sesión inicial ofrece Biblioteca al volver. Análisis limpio y 752 pruebas completas correctas, con la omisión web existente; capturas con fuentes/iconos reales revisadas a 390 y 320 px. Sin cambios compartidos, admin, datos, permisos, entrenamiento, sonido o vibración. | `docs/VISUAL_DESIGN.md` |
| COM-009 | 2026-10-10 | Oferta según acceso vigente | Implementada en desarrollo | Javier señala que «Seguir con Free» es incoherente para una cuenta Pro. La ruta /pro consulta los derechos de servidor: Pro ve «Ya tienes Pro», vigencia y acceso a Mi plan o a su preparación de origen, sin precios ni invitación a pagar o seguir en Free. Mi suscripción ofrece «Conocer Pro» solo a Free; carga y error no se interpretan como Free. No se alteran precios, cuotas, concesiones ni pagos. | `docs/PRO_LAUNCH.md` |
| MAIL-002 | 2026-10-10 | Confirmación de alta y error entre navegadores | Plantilla aplicada y comprobada en desarrollo; recepción del nuevo HTML pendiente | Javier aporta un correo de alta en inglés y un error seguido de reenvío sin correo. Se traducen asunto y HTML de confirmación en Dev conservando ConfirmationURL y PKCE; consulta remota acredita coincidencia exacta y recuperación intacta. La cuenta indicada ya estaba confirmada, aunque no había iniciado sesión. El reenvío aceptado no garantiza envío si la cuenta ya está confirmada; la interfaz explica esta posibilidad y permite iniciar sesión, recuperar contraseña o solicitar confirmación según el caso. No se consulta públicamente el estado de otras cuentas ni se cambian SMTP, límites, MFA o producción. El agente no envía correos ni utiliza la contraseña del usuario. | `docs/REFRESH_ACCOUNT_2026_10_08.md`, `tools/account_access_dev/README.md` |
| COM-008 | 2026-10-10 | Acceso real Free/Pro y pruebas administrativas | Implementada y verificada en desarrollo | Javier pide distinguir cuentas reales para probar el negocio y retoma la propuesta 8 ejercicios/4 sesiones para Free. Solicita usar su cuenta registrada para Pro y plantea gestionar accesos desde admin. Se implementan concesiones temporales de servidor, separadas de admin y de profiles.role; Free admite 8 ejercicios propios y 4 familias personales activas, Pro amplía esas cuotas y autoriza generación/adaptación. Caducar conserva datos, edición, uso e historial y detiene nuevas generaciones. Admin puede conceder/retirar únicamente accesos de prueba en un entorno habilitado por el operador; no hay selector local, compra simulada, suscripción de tienda ni cobros. Se conserva propiedad antes de comprobar Pro y el catálogo oficial no consume cuotas personales. Análisis de ambas apps limpio; 737 pruebas del deportista, 94 del admin y 16 SQL transaccionales correctas; 138 migraciones coincidentes en Dev. La cuenta solicitada recibe 30 días de Pro de prueba. La conexión de pagos sigue pendiente. | `docs/PRO_LAUNCH.md`, `docs/PRODUCT.md`, `docs/ARCHITECTURE.md` |
| UI-027 | 2026-10-10 | Marca en la contratación Pro | Aplicada y verificada | Javier pide el wordmark en lugar del texto normal de la cabecera y Pro plateado e inclinado. Aclara que la tipografía de marca solo corresponde a referencias a EntrenaOP; el resto del texto conserva el tema. ProBrandTitle reutiliza el PNG y EntrenaWordmark compartidos, adapta contraste/anchura y ofrece una etiqueta accesible única. No hay fuente instalable de marca encontrada; Javier intentará localizarla, sin atribuir a la imagen una fuente ni cambiar el tema global. Ocho pruebas Pro existentes correctas, captura real revisada, análisis limpio y 726 pruebas completas correctas con la omisión web existente. Sin cambios compartidos, admin, datos, algoritmos o derechos comerciales. | `docs/VISUAL_DESIGN.md` |
| COM-007 | 2026-10-10 | Cuotas de creación propias | Propuesta inicial concretada e implementada en COM-008 | Javier propone reforzar Pro permitiendo más ejercicios y sesiones propios: considera 7–9 ejercicios y unas 4 sesiones en Free y solicita valoración. La propuesta recomienda 8 ejercicios propios y 4 familias personales activas en total, sin contar catálogo, entrenamientos realizados, agenda ni revisiones del mismo recurso, con contadores, invitación contextual y conservación del borrador y del historial. Al pedir probar cuentas reales, Javier retoma esta propuesta y COM-008 concreta su contrato e implementación con derechos de servidor. No interpretar el estado inicial de esta fila como un pendiente vigente. | `docs/PRODUCT.md`, `docs/PRO_LAUNCH.md` |
| COM-006 | 2026-10-10 | Recorrido Pro y contratación | Diseño aprobado; interfaz inicial verificada, conexión pendiente | Javier aprueba descubrimiento y contratación mensual/anual y pide primero código, después enlazar pagos. Una app conserva tarjetas y agenda; el candado abre la oferta y el ejemplo es didáctico. Esta fase no cobra ni concede derechos: compra/restauración deshabilitadas, Perfil sin estado comercial ficticio y accesos actuales a programas conservados para desarrollo. Análisis limpio, 53 pruebas relacionadas y 726 completas correctas con la omisión web existente; capturas y texto doble a 320 px revisados. Renovación automática en el diseño aceptado; productos, proveedor, condiciones finales y protección de tarifas pendientes. Bloqueo real junto con derechos verificables de servidor; RevenueCat y tiendas móviles son la recomendación siguiente, sin añadir SDK ni cambiar Supabase ahora. | `docs/PRO_LAUNCH.md`, `docs/VISUAL_DESIGN.md` |
| COM-004 | 2026-10-10 | Precio de lanzamiento de Pro | Acordada; pagos pendientes | Javier confirma 3,99 €/mes y toma 29,99 €/año como precio para diseñar la oferta inicial, con el mismo acceso Pro. Doce mensualidades suman 47,88 €: el anual ahorra 17,89 € (37,36 %) y equivale a unos 2,50 €/mes. Son precios de lanzamiento; viabilidad económica, protección de tarifas, proveedor de cobro y condiciones contractuales definitivas siguen pendientes. COM-006 aprueba el diseño con renovación automática e incorpora su interfaz sin habilitar cobros, derechos ni restricciones de servidor. | `docs/PRODUCT.md`, `docs/VISUAL_DESIGN.md`, `docs/PRO_LAUNCH.md` |
| COM-005 | 2026-10-10 | Descuento militar | Importe y recurrencia acordados el 19/12/2026; acreditación pendiente | Javier confirma 34,95 € cada año mientras se mantenga la condición militar y prefiere evitar pedir fotos de la TMI de forma generalizada. Quedan por definir los beneficiarios específicos, la acreditación, su revisión y la renovación de precio en cada tienda. No existe verificación oficial, integración con Defensa ni recogida de documentos implementada. | `docs/PRODUCT.md` |
| UI-026 | 2026-10-10 | Accesos claros y mensajes en castellano | Implementada y comprobada | Javier confirma una única entrada «Ver preparación» en las tarjetas de Inicio/Mi plan. El detalle mantiene programa, fecha, marcas y resultados; el programa activo conserva su acceso contextual. Fotografías, estados y reglas deportivas intactos. Favoritos limitados a Mis sesiones, Mis ejercicios y Disponibilidad: se retiran destinos repetidos en calendario, herramientas o pestañas, se convierte el antiguo Crear ejercicio y se conserva orden/selección por cuenta sin rellenar huecos. Inicio usa Herramientas y retira Ver todas y la tarjeta duplicada de Biblioteca; esta conserva su pestaña. Biblioteca retira Perfil duplicado. El adaptador de autenticación traduce códigos y evita exponer errores técnicos; confirmación/recuperación conservan sus estados. Análisis limpio, 153 pruebas relacionadas y 717 completas correctas con la omisión web existente. Sin cambios SQL, dependencias, motores, negocio, admin o producción. | `docs/UX_REVIEW_2026_10_09.md`, `docs/VISUAL_DESIGN.md`, `docs/PLAN_COHERENCE_2026_10_08.md` |
| UI-025 | 2026-10-09 | Refresco de Inicio y Mi plan | Implementada y comprobada | Javier confirma quitar el botón circular de las cabeceras en la vista móvil, conservarlo en escritorio y mantener Reintentar ante errores. Se utiliza el mismo umbral de 840 px que la navegación actual para distinguir vista compacta y amplia. Tirar hacia abajo y regresar desde otra sección mantienen su recarga existente; no cambia la carga, los datos ni las rutas. Análisis limpio y 687 pruebas de raíz correctas con la omisión web existente. | `docs/UX_REVIEW_2026_10_09.md` |
| UI-024 | 2026-10-09 | Gesto de volver | Implementada y verificada | Javier pide aplicar el gesto desde el borde manteniendo la flecha. Las páginas explícitas de Flutter corrigen la detección de MaterialApp por go_router 18. Android/iOS/web usan Cupertino en consultas; con onExit o PopScope el borde solicita la misma salida protegida, antes de mover la pantalla. Cancelar permite repetir sin perder campos; fallo de borrador/guardado ocupado conserva la tarea. Sesión con series sale para retomar sin abandono; Disponibilidad vuelve a Perfil en las rutas reales. Javier precisa que Android también debe ofrecer el gesto propio con navegación de tres botones: implementado, conservando atrás del sistema. Análisis limpio, 706 pruebas correctas y una omisión web existente; 51 regresiones relacionadas incluyen iOS/Android. La primera verificación acreditó nueve regresiones correctas en Chrome con las rutas del banco Windows normalizadas en memoria. Requiere hot restart. Sin paquetes nuevos, cambios de datos, motores, fotografías, admin o producción. Javier confirma el 09/10/2026 que el gesto va muy fluido en Android físico con la configuración profile de VS Code; el tirón de debug no se reproduce, sin medición de fotogramas. iPhone físico y un recorrido autenticado completo pendientes; Javier sigue revisando preparación → Mi plan → Hoy. | `docs/VISUAL_DESIGN.md`, `docs/ARCHITECTURE.md` |
| UI-023 | 2026-10-09 | Un único acceso para añadir en Mi semana | Implementada y comprobada | Javier confirma conservar el acceso dentro de la card cuando el día está vacío y mostrar el botón flotante cuando ya tiene sesiones, sin ambos a la vez. El control cambia al añadir y al seleccionar otro día, con o sin programa en curso; el día de descanso conserva su mensaje y aloja el mismo acceso antes flotante. Se mantienen diseño, selector de sesiones, fecha elegida, agenda y reglas del programa. Análisis limpio, 15 pruebas de Mi semana y 687 pruebas de raíz correctas con la omisión web existente. Capturas de widgets actuales con agenda ficticia; sin nueva prueba autenticada ni física. | `docs/UX_REVIEW_2026_10_09.md` |
| UI-022 | 2026-10-09 | Uso cotidiano y descarte de sesión | Implementada y comprobada en desarrollo | Javier autoriza descartar también series registradas en una ejecución en curso. Flecha y botón inferior ofrecen Salir sin guardar con confirmación; cancelar/fallar conserva series, borrador y descanso. La RPC valida identidad, propiedad, confirmación y estado, elimina los resultados de esa ejecución y devuelve su cita a pendiente conservando pauta/preparación. Historial cerrado protegido; IDs privados reconocen reintentos y colas tardías, sin resultados deportivos ni borrado directo del cliente. Retirado Perfil duplicado en Inicio; Mi semana usa Añadir entrenamiento. Disponibilidad separa días/minutos con texto ampliado. FAS acota lecturas a 15 segundos y corrige errores rápidos anteriores al montaje del aviso; reintento y respuestas antiguas comprobados, sin cambiar baremo/guardado. Análisis limpio, 685 pruebas de raíz correctas y una omisión web existente. Migración 20261009000000 aplicada solo en desarrollo: 134 coincidentes, tres pruebas SQL con ROLLBACK correctas. Sin cambios de motores, fotografías, admin, dependencias, negocio o producción. Siguiente: revisión pausada de preparación/Mi plan/Hoy; gimnasio e iPhone físico pendientes. | `docs/UX_REVIEW_2026_10_09.md` |
| UI-021 | 2026-10-08 | Coherencia de Mi plan y formularios | Implementada y comprobada; recorrido autenticado posterior | Javier aporta diez fotografías y un vídeo de solapamientos, bloqueo de cambio por sesión abierta y confusión entre preparación guardada y programa iniciado. Confirma Preparaciones como nombre y Elige una preparación sin programa en curso; entiende disponibilidad/material como datos compartidos de la cuenta. Se conserva el diseño fotográfico y se distingue elección, programa, agenda y contexto. Mi plan vacío no asigna las marcas de la primera preparación; Inicio con varias y sin programa invita a elegir. El aviso abre la ejecución propia concreta aunque sea de otra semana/preparación; volver actualiza la propuesta conservando el asistente y no activa nada. Salir para retomar mantiene el bloqueo, fallo conserva pantalla y sesión cerrada fuera permite recalcular. Selectores completos, separación de campos y ayudas sin recorte; unidades, calibración y motores conservados. Análisis limpio, 671 pruebas correctas con la omisión web existente y capturas de widgets con fixtures. Desarrollo tiene 133 migraciones coincidentes; no se cambia SQL, RLS, admin, dependencias, negocio o producción. Amplía expresamente el recorrido UI-010 por petición de Javier, sin retomar Free/Pro. Revisión pausada de incoherencias es el siguiente bloque; gimnasio e iPhone físico quedan pendientes sin bloquearla. | `docs/PLAN_COHERENCE_2026_10_08.md` |
| HAPT-001 | 2026-10-08 | Vibración del temporizador en Android | Vibración física confirmada; primera oferta implementada y pendiente de prueba física | Javier aclara que usa la app nativa Samsung desde F5 y no percibe los toques, aunque oye el sonido. Flutter traduce los efectos anteriores a respuesta de teclado/reloj, sujeta al ajuste táctil del sistema. Se sustituyen solo en Android por pulsos finitos de 60/120/200 ms y doble pulso de final, con permiso normal VIBRATE, clasificación de notificación y cancelación al salir de primer plano, sin paquetes nuevos. El diálogo permite probar vibración sin sonido ni guardar ajustes; errores aislados. iOS/web conservan sus efectos. Permiso y adaptador incluidos en APK; diálogo/prueba comprobados en banco iOS. Windows seguía en d79dde3; Javier confirma pull hasta b38d974 y comunica que al relanzar sigue sin vibrar. Confirma motor funcional en ajustes y vibración activada. Se añaden trazas de desarrollo EntrenaOPVibration sobre la ruta, permiso, motor, visibilidad y condiciones de Android, sin cambiar patrones ni ajustes; diagnóstico fallido no bloquea el aviso. Análisis limpio, 653 pruebas correctas con omisión web y compilaciones Android/iOS correctas. Javier aporta dos pruebas en SM-A326B/SDK 33: motor y permiso presentes, actividad visible, modo sonido normal, interrupciones permitidas y solicitud workFinished enviada sin excepción. La ausencia de control de amplitud no impide el patrón básico. El log de Samsung cancela el patrón correcto porque las notificaciones de EntrenaOP están desactivadas; AppOps permitido y ajustes globales activos. Javier identifica la ausencia de petición de permiso. Se declara POST_NOTIFICATIONS y la prueba manual Android 13+ espera su concesión; denegación sin aviso alternativo, sin pedir cámara ni abrir diálogos durante el reloj. Se comprueba areNotificationsEnabled antes de enviar, se añade diagnóstico y ayuda en ajustes. Cancelar el borrador no revoca permisos del sistema. Javier confirma vibración física tras conceder el permiso en Samsung; percibe un pequeño adelanto sobre el sonido, aceptable y sin medición. No se compensa con un retardo fijo. Javier pide continuar con el primer uso: la primera sesión activa ofrece el permiso si falta en Android 13+ y la vibración está activada, con explicación, Permitir avisos o Ahora no. Marca local para no repetirlo, también tras la prueba manual; denegación sin bloquear la sesión ni alterar preferencias. No se pide en descarga, arranque global, pantallas cerradas o hitos del reloj. Primera entrada automática verificada en pruebas, pendiente de Android físico sin permiso; se conserva la confirmación física de la petición manual. Javier aclara que el recorrido Android está parcialmente comprobado; gimnasio e iPhone físico quedan como validaciones posteriores y no bloquean revisar las incoherencias que quiere mostrar. Sin acreditar auriculares, uso real entrenando o segundo plano ni modificar producción. | `docs/WORKOUT_AUDIO_2026_10_08.md` |
| IOS-002 | 2026-10-08 | Audio nativo en simulador | Compilación, reproducción y escucha comprobadas | Javier autoriza coordinar «Prepara EntrenaOP para iOS» en EntrenaOP MacOS. La copia y app instalada seguían en 98e037e, antes del plugin y los WAV. Se revisa el diff, avanza la copia limpia hasta 774361b con lockfile y reconstruye la ejecución. Banco sin cuenta compila en iPhone 17 Pro/iOS 26.3.1; cinco WAV idénticos al repositorio y audioplayers_darwin registrado por SPM. Reproductor confirma preparación, inicio, mitad, diez segundos, 3/2/1, final y descanso; Javier confirma «Sí, ahora suena». Análisis limpio y 621 pruebas correctas con omisión web; app principal relanzada con Supabase de desarrollo y árbol limpio. No cambia código ni sesión playback/mixWithOthers. Vibración activada y llamadas sin errores, pero su sensación física, volumen/silencio, música y auriculares quedan para dispositivos reales. | `docs/IOS_DEVELOPMENT.md`, `docs/WORKOUT_AUDIO_2026_10_08.md` |
| UI-020 | 2026-10-08 | Tiempo realizado y opciones al salir | Implementada y comprobada; audio iOS contrastado en IOS-002 | Javier muestra que el reloj escribe 20 en un campo que exige min:seg y que la flecha no permite abandonar. Las escrituras programáticas se convierten desde segundos reales (20 → 0:20; 90 → 1:30), sin alterar el formato de escritura manual ni el contrato de resultados. La flecha ofrece seguir, retomar o abandonar conservando lo realizado; reutiliza motivo y operación existentes. Cancelar o fallar mantiene sesión y borrador; el cierre encolado conserva las series. Diálogos desplazables con texto grande. Se amplía opcionalmente el guard compartido, conservando go_router y la salida predeterminada de los formularios. Análisis limpio app/admin/entrena_ui, 630/91/6 pruebas correctas con las omisiones existentes y 30 específicas. No añade descarte de resultados ni cambia motores, datos, fotografías, negocio o producción. Javier confirma audio en navegador Android y silencio en simulador iOS; autoriza coordinar el chat del Mac para investigar la compilación nativa. | `docs/SESSION_CONTROLS_2026_10_08.md`, `docs/WORKOUT_AUDIO_2026_10_08.md` |
| UI-019 | 2026-10-08 | Controles de sesión y semana | Correcciones implementadas; salida ampliada en UI-020 | Javier muestra abandono inaccesible esperando el cierre final y días de Mi semana con ancho fijo; se reproducen con regresiones y corrigen conservando datos y diseño. Abandonar depende de la ejecución en curso, admite motivo y conserva resultados; salir permite retomar. La semana ocupa el ancho disponible con desplazamiento cuando lo exige la legibilidad. Javier confirma pitidos en 3, 2, 1 segundos antes del final del trabajo, además de los hitos anteriores; sin replay al restaurar ni solapar avisos. Análisis limpio, 621 pruebas completas con la omisión web existente, capturas y banco web compilado; ocho reproducciones del intervalo de cinco segundos aceptadas en Chromium sin errores. UI-020 amplía las opciones de salida; eliminar datos registrados sigue pendiente de contrato; no se cambian planes, SQL, permisos, admin, dependencias o producción. Escucha en simulador acreditada después en IOS-002; dispositivo físico pendiente. | `docs/SESSION_CONTROLS_2026_10_08.md`, `docs/WORKOUT_AUDIO_2026_10_08.md` |
| UI-018 | 2026-10-08 | Sonidos del ejecutor | Implementada; simulador contrastado en IOS-002; físico pendiente | Javier comunica silencio en localhost, Android físico e iOS simulador y confirma avisos a mitad y diez segundos. SystemSound.alert se ignora en esas plataformas: se sustituye por cinco WAV originales locales y audioplayers 6.8.1, sin actualizar paquetes anteriores. Sonido/vibración independientes, prueba explícita sin guardar preferencias, fallos aislados y avisos sin acumulación. Coincidencias y tiempos cortos evitan duplicados; restaurar descanso conserva su duración original. Análisis app/admin limpio, 606 y 91 pruebas completas correctas con sus omisiones existentes, 27 específicas, web real y APK debug correctos. Compatibilidad SPM del paquete resuelto revisada; la compilación/escucha en simulador se acredita después en IOS-002; Android/iPhone físicos permanecen pendientes, sin garantizar segundo plano. Javier comunica revisión superficial de guardado/Evolución/fotos en simulador, sin acreditar auditoría completa. Recuperación nativa no se fuerza. Diseño, motores, derechos comerciales, SQL y producción se conservan. | `docs/WORKOUT_AUDIO_2026_10_08.md`, `docs/IOS_DEVELOPMENT.md` |
| IOS-001 | 2026-10-08 | Desarrollo iOS en Mac | Implementada y comprobada en simulador | Javier autoriza preparar y actualizar las herramientas necesarias del Mac. Se instala Flutter 3.47.5/Dart 3.13.4, conservando el SDK anterior y los lockfiles. Las migraciones del SDK establecen mínimo iOS 15, ciclo UIScene y plugins mediante Swift Package Manager. Se mantiene el callback es.entrenaop gestionado por Supabase/app_links y se usa solo desarrollo. Compilación y arranque comprobados en iPhone 17 Pro/iOS 26.3.1, Supabase inicializado, análisis limpio y 591 pruebas correctas (una exclusiva web omitida). Login, correo real iOS y firma/dispositivo físico no quedan acreditados. | `docs/IOS_DEVELOPMENT.md` |
| UI-017 | 2026-10-08 | Pulido de formularios | Tramo localizado implementado y comprobado | Continuación autorizada de UI-008 tras guardar UI-016. Se reproducen y corrigen desbordamientos con texto doble en el tipo de nuevo programa y los selectores de ejercicio compartidos. Las selecciones se muestran completas; poco ancho/texto ampliado coloca los controles de foto bajo la vista previa sin cambiar proveedor, proporción o encuadre. Ambos tipos de programa conservan nombre/tipo tras fallo y reintento, creando solo borradores. Análisis limpio en app/admin/paquete y baterías completas: 591, 91 y 8 correctas, con las omisiones existentes. Seis recorridos y 12 capturas actuales revisadas. No cambia datos, permisos, navegación, motores, negocio, portadas de Inicio/Mi plan o producción. No cierra todo el pulido ni el recorrido autenticado. | `docs/REFRESH_FORMS_2026_10_08.md`, `docs/VISUAL_DESIGN.md` |
| UI-016 | 2026-10-08 | Evolución: tipo histórico de sesión | Implementada y comprobada en desarrollo | Javier autoriza continuar el filtro pendiente. Se explica antes de aplicar el contrato: el servidor conserva Carrera, Fuerza/acondicionamiento o Mixta al iniciar, según bloques de trabajo y política block_format_v1; calentamiento/vuelta a la calma no hacen mixta una carrera. Tipo y política son inmutables; las ejecuciones anteriores siguen Sin clasificar, sin inferencia ni backfill. El filtro se combina con preparación, fechas y estado antes de paginar, conservando consulta al refrescar/fallar. Selectores completos con texto ampliado. Análisis limpio, 591 pruebas de raíz y 25 específicas correctas; una exclusiva web omitida. Tres recorridos y 15 capturas de widgets actuales revisadas. Migración aplicada solo en desarrollo: 133 coincidentes y cuatro pruebas SQL con ROLLBACK correctas. No cambia Inicio/Mi plan, fotografías, código admin, motores, negocio, paquetes o producción. Comparación configurable y recorrido autenticado global permanecen abiertos. | `docs/HISTORY_SESSION_TYPE_2026_10_08.md`, `docs/ARCHITECTURE.md`, `docs/VISUAL_DESIGN.md` |
| UI-015 | 2026-10-08 | Evolución: comparación de marcas | Implementada y comprobada en desarrollo; filtro deportivo y comparación configurable pendientes | Javier pide continuar Evolución. Se explica y aplica comparación de mediciones originales dentro de la misma prueba y versión: Tropa conserva columna/hito/unidad/dirección, FAS usa exclusivamente su catálogo versionado compatible y los controles válidos de 2 km se mantienen separados de evaluaciones oficiales. Prueba y fechas conservadas al refrescar/fallar; diferencias precisas y tarjetas con expansión propia por resultado. El comparador anterior de Tropa también descarta versiones o contextos incompatibles. Los programas configurables conservan sus snapshots e informan de los datos históricos que faltan para comparar, sin reconstruirlos desde una definición actual. Análisis limpio, 579 pruebas de raíz correctas y seis recorridos de captura; una prueba exclusiva web omitida. Sin cambios en motores, negocio, fotografías, Inicio/Mi plan, admin, SQL o producción. No cierra toda Evolución ni el recorrido autenticado. | `docs/MEASUREMENT_COMPARISON_2026_10_08.md`, `docs/PHYSICAL_ASSESSMENT_DOMAIN.md`, `docs/ARCHITECTURE.md` |
| UI-014 | 2026-10-08 | Organización del detalle admin | Implementada y comprobada en desarrollo | Javier pide avanzar con el refresh mientras no puede probar el correo desde el móvil. Se adelanta este tramo del pulido UI-008: índice fijo de Contenido, Evaluación y Entrenamiento dentro del detalle, conservando secciones montadas, pruebas desplegadas y formularios retenidos. Portada/publicación en Contenido, calificación/pruebas/baremos en Evaluación y sesiones/vínculos en Entrenamiento. Los destinos siguen usando go_router; el índice solo desplaza la misma página. Baremo publicado ofrece «Ver», los errores de módulos/fuerza permiten reintentar y una prueba ya vinculada no se presenta como inexistente. Acciones y selectores admiten pantalla estrecha y texto grande. Análisis admin limpio, 89 pruebas y seis recorridos de captura correctos; una captura optativa existente omitida. No cambia deportista, portadas/encuadres, motores, contratos, SQL, permisos, negocio ni producción. Correo real y revisión autenticada siguen pendientes; el resto del pulido transversal no se considera terminado. | `docs/REFRESH_ADMIN_2026_10_08.md`, `docs/VISUAL_DESIGN.md` |
| MAIL-001 | 2026-10-08 | Correo de recuperación | SMTP y plantilla comprobados; recepción en Gmail y recuperación web confirmadas por Javier | Javier confirma `acceso@entrenaop.es` como dirección propia de acceso, separada de su correo personal de empresa, y autoriza configurarla. Completa la creación del buzón en Hostinger y guarda su SMTP en Supabase. Confirma después haber cambiado la contraseña y guardado los cambios: la credencial vigente es distinta de la vista en la captura y la rotación deja de estar pendiente. Consulta remota acredita la configuración de envío y el asunto/HTML españoles versionados, con el enlace de Auth conservado. Solo recuperación está personalizada; la API activa sus indicadores derivados y el verificador protege los de otros correos. Segunda aplicación idempotente y cinco regresiones locales correctas. Supabase mantiene la cuota inicial de SMTP propio de 30 correos/hora y 60 segundos por usuario; se combina con los 100 diarios de Hostinger. Javier aporta el correo real recibido en la bandeja de Gmail, con remitente, asunto español y logotipo visibles. Solicita desde Chrome de F5 y abre en Chrome habitual: se comprueba que Flutter usa un perfil temporal distinto en localhost:55554, lo que explica el rechazo esperado de PKCE. Al repetir desde el mismo perfil y origen confirma «funciona perfectamente». La firma/alineación del mensaje, prueba nativa y comprobaciones adversas contra Auth real siguen pendientes; el agente no accede a su contraseña ni acredita producción. No se amplían cuotas ni se cambian confirmación, MFA, otras plantillas, DNS o planes. | `tools/account_access_dev/README.md`, `docs/REFRESH_ACCOUNT_2026_10_08.md` |
| UI-013 | 2026-10-08 | Cuenta: recuperación y confirmaciones | Implementada y comprobada con pruebas; recuperación web confirmada por Javier; revisión nativa pendiente | Javier autoriza continuar Cuenta y pide seguridad del recorrido. El SDK distingue recuperación del acceso normal y Supabase Auth autoriza el cambio. Pantallas persistentes de solicitud, confirmación, enlace rechazado y contraseña actualizada; reintento conserva campos. Un marcador por propietario conserva solo el recorrido local, sin conceder derechos. Respuestas tardías no trasladan identidad ni confirmación a otra cuenta. Callback web/móvil y lista de retornos comprobada únicamente en desarrollo, conservando confirmación de correo, límites y MFA remotos. MAIL-001 acredita recepción y recuperación web confirmadas por Javier. Revisión localizada posterior: 24 regresiones correctas; persistencia móvil predeterminada en SharedPreferences y ausencia de accesos a eliminación de cuenta/política de privacidad en la app. Keychain se recomienda para estudiar, sin aplicarlo; eliminación y política son requisitos de publicación citados de Apple. No acredita auditoría integral del login, prueba iOS ni producción. | `docs/REFRESH_ACCOUNT_2026_10_08.md`, `docs/ARCHITECTURE.md`, `docs/VISUAL_DESIGN.md` |
| VID-006 | 2026-10-18 | Elegir fotograma en ADMIN | Implementada y comprobada en desarrollo web | Javier autoriza elegir un instante del vídeo como portada. Selector web con barra temporal, vídeo pausado y captura del fotograma decodificado; espera a terminar la búsqueda antes de habilitar la captura. Usa la reproducción firmada existente, sin duplicar vídeos ni modificar Bunny, esquema o permisos. Imagen optimizada por el flujo actual, aplicada al borrador con sustitución expresa y publicada al guardar. Cancelar, fallar o cambiar el vídeo descarta la captura. Portada de las flexiones elegida a 1,51 s, guardada y contrastada al reabrir. Análisis de ambas apps limpios y 139 pruebas ADMIN correctas con una omisión previa. web 1.1.1 pasa de transitoria a directa sin cambiar versión. Selector limitado a ADMIN web. | `docs/VIDEOS.md`, `docs/PRODUCT.md` |
| VID-005 | 2026-10-18 | Portada automática y vídeos personales | Implementada y comprobada en desarrollo | Javier pide obtener la foto del vídeo y aclara que no quiere alojamiento de vídeos de deportistas. ADMIN usa la miniatura de Bunny al quedar listo el vídeo si no hay foto; respeta la elegida o retirada y permite sustitución expresa. Descarga JPEG acotada y optimización hasta 500 KiB; guardado en la imagen oficial existente, sin esquema nuevo ni firmas persistidas. Acción de miniatura y subidas reservadas a administradores en servidor. El deportista solo guarda una URL HTTPS externa y privada, sin subir/importar/copiar el archivo a Bunny; aclarado el campo. No se elimina el enlace personal ni se implementan subidas de entrenadores. Prueba real de portada de 42154 bytes en el vídeo existente; análisis limpios, 970 raíz y 135 ADMIN con omisiones previas, catorce del editor, dieciséis HTTP y SQL con ROLLBACK correctos; 163 migraciones coincidentes. | `docs/VIDEOS.md`, `docs/PRODUCT.md` |
| VID-004 | 2026-10-18 | Foto, vídeo y audio en la ficha | Implementada y comprobada en web; aceptación móvil de la nueva interfaz pendiente | Javier señala la duplicación entre foto superior y vídeo al pie y confirma que el clip se ve bien en sus capturas de móvil. Un único bloque superior compartido en Biblioteca y técnica de sesión: la foto sirve de portada con Play, se conserva al cargar y se sustituye por el vídeo; no se descarga ni reproduce al abrir la ficha. El toque inicia carga/reproducción, con Play disponible si el navegador exige otra interacción; pausa, progreso y repetición en el mismo bloque. Javier descarta controles de silencio: el audio se conserva tal como venga en el archivo y subirá sin sonido lo que no quiera que se escuche. Sin cambios de audio en servidor, volumen, bucle ni duración máxima. Análisis limpio, 970 pruebas raíz correctas con la omisión previa y clip real reproducido en web a 390 px; nueva interfaz y caché nativa pendientes de contraste en móvil. | `docs/VIDEOS.md`, `docs/PRODUCT.md` |
| VID-003 | 2026-10-18 | Alojamiento y gestión de vídeos | Bunny conectado y recorrido web real comprobado en Dev; móvil pendiente | Javier autoriza comenzar con Bunny para catálogo oficial y futura subida de entrenadores, empezando por ADMIN y clips oficiales de hasta diez segundos (VID-002 ampliada el 18/10/2026). Registro de activos, firma en servidor, subida TUS, comprobación previa a publicación y caché móvil acotada; referencias estables e instantáneas conservadas. Migración y función solo en Dev. Biblioteca y cinco secretos conectados; clip propio de 3.008 s subido, verificado, publicado y reproducido completo en ADMIN y app web. MP4 360p de 249464 bytes; URL sin firma devuelve 403. Corregida la consulta del catálogo del deportista con cuenta admin para leer públicos y propios antes de resolver fotos. Análisis raíz limpio y 967 pruebas correctas con la omisión previa. Faltan aceptación física, precisión fraccionaria y consumo medido; el bloque sigue abierto. Entrenadores, cuotas comerciales, vídeos largos y proveedores externos opcionales no se implementan anticipadamente. | `docs/VIDEOS.md`, `docs/PRODUCT.md`, `docs/ARCHITECTURE.md` |
| VID-002 | 2026-10-18 | Duración de vídeos de ejercicios | Máximo ampliado a diez segundos; contraste real de VID-003 pendiente | Javier corrige el máximo inicial de cinco segundos (17/10/2026): admite clips de ocho a diez segundos cuando la demostración lo necesite y se fija diez como techo, revisable en el futuro. Se coordinan validación de servidor, constraint con nueva migración, textos de ADMIN y pruebas; los vídeos existentes siguen válidos. Entrada de 20 MiB, MP4 de 5 MiB y caché de 100 MiB se conservan. Estimaciones con calidad, tamaño y transferencia real, sin asumir otra descarga por cada repetición local. Reproducción automática y bucle siguen pendientes. | `docs/PRODUCT.md`, `docs/VIDEOS.md` |
| VID-001 | 2026-10-08 | Gestión de vídeos | Diseño aplazado por Javier a otro chat | La consulta actual utiliza la URL HTTPS del ejercicio; guardar el enlace no sube ni aloja el archivo. Javier decide tratar en otro chat el alojamiento, las subidas y la gestión de vídeos de EntrenaOP. El reproductor y la apertura del enlace original implementados en UI-012 no implican un proveedor ni un sistema de carga acordados. | `docs/PRODUCT.md` |
| UI-012 | 2026-10-08 | Biblioteca y conservación de fotografías | Implementada y comprobada en desarrollo | Javier confirma conservar el aspecto de Inicio/Mi plan y pide resolver las fotos que desaparecen al navegar y continuar Biblioteca. Las portadas web usan el proveedor de Flutter para evitar la redecodificación del elemento HTML compartido; móvil conserva caché en disco. Biblioteca reproduce vídeo bajo demanda y abre referencias externas; los ejercicios personales privados tienen edición con borrador protegido, error persistente, foto conservada/sustituida/retirada y retorno con búsqueda conservada. `update_personal_exercise` valida autoría, contenido y ruta privada en servidor y guarda contenido e imagen en una transacción. Las ejecuciones anteriores conservan sus instantáneas. Sin rediseño de tarjetas, negocio Free/Pro, cambios deportivos ni producción. Borrado/archivado de ejercicios no forma parte de este cierre. | `docs/REFRESH_LIBRARY_2026_10_08.md`, `docs/VISUAL_DESIGN.md`, `docs/ARCHITECTURE.md` |
| UI-011 | 2026-10-07 | Resultados y consulta del historial | Implementada y comprobada en desarrollo | Continuación autorizada de UI-010: Marcas abre resultados propios de la preparación, con registro explícito mediante los formularios existentes. El historial permite filtrar por preparación, fechas y estado y consultar sesiones antiguas por páginas, conservando criterios y profundidad al volver. Las consultas se renuevan por cuenta y descartan respuestas anteriores; los errores permiten reintentar conservando resultados. Se mantienen snapshots, versiones y cálculos existentes. No incorpora comparativas nuevas ni cambia Inicio, Mi plan, portadas, catálogo, gestión de preparaciones, motores o negocio. | `docs/REFRESH_EVOLUTION_2026_10_07.md`, `docs/ARCHITECTURE.md`, `docs/VISUAL_DESIGN.md` |
| UI-010 | 2026-10-07 | Separación del refresh y del negocio | Confirmada por Javier; continuidad acotada en UI-011 | Tras COM-003 se conserva la base restaurada: Inicio/Mi plan cerrados, tarjetas fotográficas, catálogo y gestión de preparación actuales. Javier autoriza continuar por resultados, filtros e historial, implementados en UI-011. Descubrimiento comercial, fichas de venta, cuotas, derechos y suscripciones se tratarán en otro chat; los motores siguen aparte. Las ideas útiles de la maqueta no autorizan recuperar composiciones descartadas ni el selector COM-002. Cada tramo delimita archivos y recorridos, contrasta imágenes del código real y se valida antes de guardarlo. Si necesita cambiar áreas apartadas, se explica primero la ampliación de alcance. La delimitación inicial fue documental. | `docs/REFRESH_STATUS_2026_10_07.md`, `docs/VISUAL_DESIGN.md`, `docs/ROADMAP.md` |
| COM-003 | 2026-10-07 | Retirada de la simulación comercial | Confirmada por Javier; reversión aplicada | Javier pide recuperar el estado anterior al bloque `308ae18` y tratar el negocio en un chat aparte. Se revierte el bloque completo, incluida la reorganización de accesos y la ficha básica, conservando el historial de Git y recuperando código y pruebas de `82d74df`. UI-009 permanece pendiente; no se continúa su implementación en este bloque. La futura cuenta Free/Pro debe derivar sus derechos de servidor y del ciclo real de pago/suscripción, con recorridos acordados que conserven identidad visual, datos e historial. No se modifica Supabase ni producción. | `docs/PRODUCT.md`, `docs/VISUAL_DESIGN.md`, `docs/ROADMAP.md` |
| COM-002 | 2026-10-07 | Selector temporal Free/Pro | Retirada por COM-003 | El selector de Perfil y sus guardas locales se implementaron en `308ae18` como simulación de desarrollo. Javier descarta continuar con ese enfoque y se retira la implementación completa. No representa derechos comerciales vigentes ni una autorización para recuperar el selector en una tarea posterior. | `docs/PRODUCT.md`, `docs/ARCHITECTURE.md` |
| COM-001 | 2026-10-07 | Free/Pro y descubrimiento | Reparto confirmado por Javier; diseño e implementación pendientes | Free incluye ritmos, calculadora PAEF/PAFAS, sesiones propias limitadas (dos o tres, cifra pendiente), un límite de ejercicios por concretar y algunas sesiones de EntrenaOP. Los programas que generan/adaptan entrenamiento con los algoritmos son Pro. Oferta, cuotas definitivas, precios, contratación y derechos de servidor no están implementados. El catálogo y Tus preparaciones se revisarán sin presentar programas futuros como publicados; tarjeta «+ Añadir» naranja translúcida y descubrimiento visible son propuestas de composición. «Herramientas» es el nombre preferido; retirar el acceso grande de Biblioteca sigue en revisión. Los otros puntos del borrador comercial anterior no se consideran aprobados por esta confirmación. | `docs/PRODUCT.md`, `docs/VISUAL_DESIGN.md` |
| UI-009 | 2026-10-07 | Descubrimiento de programas | Alcance corregido por Javier; implementación pendiente | La prioridad es descubrir otro programa desde la vista actual con acceso completo, futuro Pro. El alcance es reorganizar accesos, conservando el aspecto actual: tarjetas fotográficas, encuadres, estados, nombres, fechas y «Gestionar preparación». Javier rechaza sustituirlas por una tarjeta genérica de programa en curso y duplicar «Añadir preparación» con un bloque «Explora programas». Se plantea una única entrada al catálogo dentro de Tus preparaciones, con la tarjeta «+ Añadir» antes solicitada; su colocación concreta sigue siendo propuesta. Para quien ya tiene acceso, la ficha ofrece preparar/empezar, no una nueva venta de Pro. Se respeta STR-026/027: varias preparaciones guardadas, un único generador; explorar o añadir no pausa el actual y activar otro explica el cambio, conserva progreso y retira las prescripciones pendientes sin empezar. Las maquetas no acreditan implementación ni suscripciones. | `docs/PRODUCT.md`, `docs/VISUAL_DESIGN.md`, `docs/PROGRAMA_ADAPTATIVO.md` |
| DEV-002 | 2026-10-06 | Git y colaboración | Confirmada por Javier | El árbol local actual es la referencia de esta consolidación; los chats/ramas anteriores aportan contexto, no sustituyen archivos. Javier autoriza guardar y subir cada bloque terminado y validado, sin repetir autorización. No incluye despliegues, producción ni reescritura de historial. | `AGENTS.md`, `docs/AUDIT_2026_10_06.md` |
| STR-033 | 2026-10-06 | Contexto de entrenamiento | Implementada en desarrollo | Perfil y Mi programa usan el mismo contexto de días, minutos y material exacto del coordinador. Las preferencias antiguas solo ayudan a completarlo; guardar no reinicia ni borra resultados. | `docs/PROGRAMA_ADAPTATIVO.md` |
| UI-007 | 2026-10-06 | Navegación de tareas | Confirmada por Javier e implementada | Consulta conserva la posición de cada sección; configuración y entrenamiento se abren sin barra. Salidas según cambios pendientes, borradores recuperables y series confirmadas, sin confundir salir con abandonar. | `docs/VISUAL_DESIGN.md` |
| UI-008 | 2026-10-06 | Fiabilidad y claridad de recorridos | Refresh aprobado; primer tramo implementado y validado | Javier aprueba el informe de UX: conservar formularios hasta guardar, refrescar sin perder estado, retorno contextual y resultado, recuperación de cuenta, Mi plan centrado en programa/semana, Evolución con datos comparables e historial, Biblioteca operativa y admin ordenado. Todas las pantallas usan go_router; StatefulWidget sigue siendo válido para estado temporal de interfaz, sin trasladar reglas ni acceso a Supabase al widget. Primer tramo: router admin por URL, protección de evaluaciones/editor, guardado retenido en referencias/programas/ejercicios, cierre de sesión accesible y búsquedas admin. El resto permanece pendiente y no se modifican algoritmos. | `docs/VISUAL_DESIGN.md`, `docs/ARCHITECTURE.md` |
| DOC-001 | 2026-09-25 | Colaboración | Implementada | Las decisiones relevantes no permanecerán únicamente en un chat: se registran aquí y se desarrollan en el documento de dominio correspondiente. | `AGENTS.md` |
| ARCH-001 | 2026-10-03 | Arquitectura | Reafirmada por Javier | Clean Architecture es el criterio permanente del proyecto: dominio independiente de Flutter/Supabase, adaptación de datos en la capa de datos y presentación mediante los contratos y casos de uso pertinentes. Los paquetes compartidos separan entidades/reglas de sus codecs; se mantienen capas con valor real, sin boilerplate por plantilla. | `docs/ARCHITECTURE.md` |
| UI-001 | 2026-10-04 | Identidad visual | Aplicada en desarrollo a ambas apps; pulido por recorridos | Material 3 se mantiene como infraestructura y EntrenaOP añade un sistema visual centralizado propio. Javier confirma que también debe aplicarse al admin, conservando su densidad funcional. El paquete local de presentación `entrena_ui` comparte tema, tokens, tarjetas y wordmark oficial sin corredor ni eslogan; no conoce dominio, permisos ni persistencia. Ambas apps heredan superficies y controles comunes. Portada, acceso, Mi plan, perfil y panel admin tienen composición de marca; se retiran excepciones neutras locales en el resto de recorridos sin borrar significados de estados. | `docs/VISUAL_DESIGN.md` |
| UI-002 | 2026-10-05 | Organización visual | Inicio y navegación auxiliar aplicados en desarrollo; Evolución ampliada parcialmente | Javier aprueba la maqueta y su implementación. Inicio conserva el calendario arriba, muestra la sesión de la fecha o el siguiente paso necesario y mantiene Tus preparaciones como bloque central. Ritmos y PAEF/PAFAS son tarjetas visibles; Biblioteca tiene acceso propio y Mis sesiones abre su pestaña directamente. Los favoritos personalizan hasta cuatro destinos y su orden, guardados por cuenta en el dispositivo, sin esconder funciones ni cambiar el diseño. Disponibilidad pertenece a Perfil; se conservan formulario, datos y consumidores. Evolución muestra actividad registrada y accesos a marcas por preparación, conservando los historiales personales. Los indicadores de tendencia quedan pendientes. La navegación inicial de cuatro pestañas se amplía mediante UI-003. UI-026 depura después los favoritos a tres destinos personales sin duplicados. No se modifican algoritmos en este chat. | `docs/VISUAL_DESIGN.md` |
| UI-003 | 2026-10-05 | Biblioteca central | Implementada en desarrollo | Javier confirma la maqueta «Por contenido»: Biblioteca ocupa la tercera de cinco pestañas (Inicio, Mi plan, Biblioteca, Evolución, Perfil). Agrupa sesiones y ejercicios, separando EntrenaOP de contenido propio, con botones explícitos de creación en las tarjetas personales. Mi plan conserva planificación y prescripción; herramientas y baremos no se mezclan con la Biblioteca. Se reutilizan casos de uso, repositorios y editores actuales; la nueva lectura de ejercicios tiene Cubit de presentación y respeta autoría/origen sin sustituir RLS. Se conservan los enlaces anteriores de sesiones. Sin cambios de algoritmos, datos, permisos ni dependencias. | `docs/VISUAL_DESIGN.md` |
| UX-ENTRY-001 | 2026-10-26 | Primer acceso y descubrimiento de herramientas | Maquetas propuestas descartadas; alternativa pendiente de acuerdo | Javier rechaza las cuatro láminas exploratorias de este chat sobre Inicio, consultas FAS, alta de preparación y acceso a ritmos/entrenador, y pide replantear el enfoque. Esas imágenes no constituyen un diseño aprobado ni autorizan modificar Inicio, navegación o el guardado personal. Siguen abiertas la orientación inicial, la visibilidad de las herramientas y la consulta de baremos para otras personas; ninguna alternativa nueva se presenta como acordada o implementada. | `docs/VISUAL_DESIGN.md` |
| UX-ENTRY-002 | 2026-10-26 | Bienvenida y acceso mediante invitación | Acuerdo parcial histórico; implementación posterior retirada en UX-ENTRY-003 | Javier valoró favorablemente una bienvenida breve, poder omitirla y priorizar la revisión de invitaciones sin exigir preparación propia. Estos criterios no autorizan reintroducir la implementación posteriormente rechazada. Se conserva el acceso anterior mientras se reconsidera el diseño. | `docs/VISUAL_DESIGN.md` |
| UX-ENTRY-003 | 2026-10-26 | Bienvenida sobre recorridos existentes | Rechazada por Javier; bloque revertido | Tras autorizar y recibir la implementación de a99ae39b, Javier indica que no le gusta y pide volver a lo anterior. Se revierte íntegramente ese bloque: bienvenida, acceso adicional a Herramientas, reapertura desde Perfil y continuidad nueva de invitaciones. Se restauran código y recorridos anteriores sin reescribir historial ni alterar datos personales. Cualquier alternativa queda pendiente de un nuevo acuerdo. | `docs/VISUAL_DESIGN.md` |
| UI-004 | 2026-10-05 | Búsqueda en Biblioteca | Implementada en desarrollo | Javier solicita búsqueda y filtros para sesiones y ejercicios. Texto visible y filtros adicionales desplegables; sesiones por tipo y duración disponible, ejercicios por grupo muscular, tipo/medición, material y dificultad, con opciones del catálogo real. Criterios combinables, recuento, limpieza y vacío de búsqueda distinto del vacío de colección. Cada pestaña conserva sus criterios sin mezclar autorías; filtrar no cambia ni vuelve a consultar los datos. No se inventan formatos de sesión ausentes del resumen. Presentación separada de casos de uso, repositorios y algoritmos. | `docs/VISUAL_DESIGN.md` |
| UI-005 | 2026-10-06 | Icono de aplicación | Recursos corregidos en desarrollo | Javier entrega el icono OP para Android, iOS y favicon web y descarta expresamente el marco blanco tras verlo en navegador. Se conserva el original como referencia, pero los recursos se generan desde un maestro con fondo oscuro hasta los bordes; los márgenes adaptables también son oscuros. Una comprobación detecta el marco del original y verifica su ausencia en todas las variantes, junto con tamaños, opacidad y zonas seguras. Sin nuevas dependencias ni cambios del wordmark interior, admin o algoritmos. | `docs/VISUAL_DESIGN.md` |
| UI-006 | 2026-10-06 | Portadas de preparaciones | Acordada; implementada en desarrollo | Javier aprueba el editor en el admin web y confirma Supabase Storage con imágenes optimizadas y caché, sin portadas hardcodeadas. Fotografía velada y previsualización del deportista en móvil/escritorio; el tratamiento pertenece al tema compartido. Tras probarlo, pide encuadres independientes para tarjeta y cabecera, manteniendo la misma foto. El editor permite seleccionar qué formato ajustar y guarda ambos puntos de interés; las portadas anteriores conservan su posición. Metadatos editoriales independientes de pruebas y algoritmos, escritura administrativa en servidor, rutas inmutables y control de revisión. Admin, tarjetas y cabecera conectados; migraciones y pruebas SQL comprobadas solo en desarrollo. Pendiente comprobación autenticada en dispositivos; producción no se modifica. | `docs/VISUAL_DESIGN.md` |
| DEV-001 | 2026-10-03 | Desarrollo | Autorizada por Javier | En desarrollo, los datos de ensayo, incluidos historiales, pueden corregirse, sustituirse o borrarse cuando el diseño lo necesite; no condicionan la nueva arquitectura. Se elige la operación necesaria y comprobable, sin extender esta autorización a producción. Incluye sustituir la plancha ambigua por una variante definida. Amplía PLAN-019 a los datos de ensayo del resto del producto. | `docs/CONTRATO_FUERZA_RENDIMIENTO_V1.md` |
| RUN-001 | 2026-09-29 | Carrera | Acordada | Si la preparación ya tiene un 2.000 m oficial reciente y compatible, su marca basta como referencia inicial provisional: no se exige además Cooper ni VAMEVAL. Si necesita otro test de referencia, Cooper (distancia en doce minutos) será la opción principal y VAMEVAL continuo en pista la alternativa; el usuario elegirá solo uno. Ambos podrán ofrecerse después como calibración opcional. Se recomendará medir en pista por precisión y familiaridad con la prueba, sin exigir acceso a ella para comenzar. El 2.000 m oficial conserva su función y baremo propios. | `docs/ALGORITMO_CARRERA_V1.md` |
| RUN-002 | 2026-09-29 | Carrera | Pendiente | Falta cerrar la versión exacta del protocolo VAMEVAL (audio, velocidad inicial, incrementos, criterio de finalización y etapa computada) y la calibración de la prescripción. La velocidad media de Cooper no se presentará como VAM ni el 2.000 m se etiquetará como VAM por su distancia. La ventana temporal acordada se documenta en RUN-005. | `docs/ALGORITMO_CARRERA_V1.md` |
| RUN-003 | 2026-09-25 | Carrera | Implementada | El control específico de 2.000 m registra intentos fechados, RPE y datos opcionales; todavía no recalcula automáticamente una semana. | `docs/ROADMAP.md` |
| RUN-004 | 2026-09-29 | Carrera | Acordada | El test elegido sitúa el punto de partida, pero no fija por sí solo ritmos, umbrales ni una semana. La primera pauta usa disponibilidad, carga reciente, fuerza y estado de salud; puede empezar solo con carrera fácil cuando falte base. La adaptación posterior atiende a sesiones realizadas, esfuerzo, molestias y nuevas marcas comparables del mismo protocolo. | `docs/ALGORITMO_CARRERA_V1.md` |
| RUN-005 | 2026-09-30 | Carrera | Selección inicial implementada en desarrollo | Una medición de carrera del mismo programa y protocolo compatible se puede sugerir directamente hasta el día 30 inclusive. Del día 31 al 45 inclusive exige confirmación explícita de continuidad y cuatro semanas actuales sin interrupción de carrera ni molestias para elegirla. Desde el día 46 permanece en historial, pero no se usa para fijar ritmos; se pide control nuevo. Una fecha futura se rechaza. La elección guarda solo el origen y el intento, se vuelve a resolver y puede caducar después de guardada. Son días civiles desde la realización y una regla de producto, no una garantía fisiológica. Solo el piloto FAS consume hoy la selección para publicar sesiones de carrera. | `docs/RECORRIDO_CARRERA_2K.md` |
| RUN-006 | 2026-10-01 | Carrera | Criterio acordado; margen pendiente | La meta deportiva puede ser mejorar sin cifra, alcanzar una marca elegida o superar el mínimo oficial del programa con una holgura. El 7:45 propuesto para el caso de 7:58 es un ejemplo personal, no una regla general. No se impondrá un margen universal de diez segundos: debe decidirse por programa y prueba antes de convertirlo en prescripción. | `docs/ESPECIFICACION_CEREBRO_CARRERA_2K.md` |
| EVAL-001 | 2026-09-25 | Evaluación | Acordada | La evaluación inicial se inicia dentro del programa elegido y solicita solo información pertinente para planificarlo. No existe una batería física general obligatoria fuera de los programas. | `docs/PHYSICAL_ASSESSMENT_DOMAIN.md` |
| EVAL-002 | 2026-09-25 | Evaluación | Acordada | El usuario introduce manualmente lo que ha hecho. Una marca anterior solo se sugiere si es pertinente para el programa, tiene protocolo compatible y sigue vigente; se muestra su fecha y el usuario decide si usarla. No se autocompletan evaluaciones ni se trasladan puntuaciones entre programas. En Tropa se retiró el bloque que mostraba automáticamente un antecedente general solo por coincidir el catálogo. | `docs/PHYSICAL_ASSESSMENT_DOMAIN.md` |
| EVAL-003 | 2026-09-25 | Evaluación | Implementada | La calculadora FAS sigue accesible sin preparación; guardar un test es explícito. Un test guardado desde ella solo puede alimentar su propio programa, Mejora FAS, mediante asociación manual. No puede alimentar ningún otro programa. | `docs/PHYSICAL_ASSESSMENT_DOMAIN.md` |
| EVAL-004 | 2026-09-25 | Evaluación | Pendiente | La asociación de un test personal a Mejora FAS usa provisionalmente 30 días. Falta validar la vigencia por tipo de prueba para futuras sugerencias en otros programas; este plazo no es una regla universal. | `docs/PHYSICAL_ASSESSMENT_DOMAIN.md` |
| EVAL-005 | 2026-09-25 | Evaluación | Implementada en desarrollo | El administrador define pruebas propias de cada programa borrador con nombre, unidad, dirección favorable, protocolo y política de intentos. Un programa completo puede publicarse; el deportista registra su evaluación dentro de la preparación correspondiente. | `docs/PHYSICAL_ASSESSMENT_DOMAIN.md` |
| EVAL-006 | 2026-09-26 | Evaluación | Implementada | Un borrador de programa admite ejercicios comunes o específicos de la columna H/M del baremo, tramos de marcas y puntos por columna, fuente y versión, y una regla global de media o suma con mínimos por ejercicio y total. La columna se selecciona expresamente en la simulación; no se deduce de la identidad del perfil. | `docs/PHYSICAL_ASSESSMENT_DOMAIN.md` |
| EVAL-007 | 2026-09-26 | Evaluación | Implementada en desarrollo | Las tablas de marcas y puntos del anexo II de BOE-A-2026-15055 están en el borrador CNP 2026: agilidad y 1.000 m para ambas columnas, dominadas H y suspensión M, cero eliminatorio y media mínima de cinco. Agilidad admite segundo intento solo si el primero es nulo; el cálculo registra los nulos y da cero si no hay marca válida. El borrador no se publica automáticamente. | `docs/PHYSICAL_ASSESSMENT_DOMAIN.md` |
| EVAL-008 | 2026-09-26 | Evaluación | Implementada en desarrollo | El administrador puede crear, editar y borrar pruebas y tramos de baremo en borradores. Cada tramo define desde/hasta y puntos por columna; los umbrales mínimos y de máxima puntuación se derivan de esos tramos y de la regla general, evitando límites duplicados. Cambiar la unidad, dirección, columna o resolución con tramos existentes exige confirmar su borrado. Las pruebas publicadas permanecen inmutables. | `docs/PHYSICAL_ASSESSMENT_DOMAIN.md` |
| EVAL-009 | 2026-09-27 | Evaluación | Recorrido de evaluación implementado en desarrollo | Javier crea y modifica en ADMIN reglas, pruebas H/M y edad, mínimos o tramos, vigencia, edad oficial y política de intentos. Puede pegar tablas extensas, revisar cobertura y publicar el borrador completo. El deportista introduce manualmente sus marcas e intentos nulos dentro de su preparación, consulta aptitud, puntos y margen y guarda un historial ligado al programa y versión. Los baremos publicados son inmutables; ADMIN puede copiarlos a un borrador con versión nueva sin alterar historiales. Una modalidad normativa distinta se configura como programa distinto. Falta consumir esta evaluación genérica en el algoritmo semanal y decidir cómo se ofrece una nueva edición a preparaciones ya activas. | `docs/PHYSICAL_ASSESSMENT_DOMAIN.md` |
| EVAL-010 | 2026-09-29 | Evaluación | Implementada en desarrollo | Tropa registra sus cuatro marcas oficiales desde su preparación con el catálogo vigente ya publicado. Los nuevos intentos se vinculan expresamente a esa preparación y allí se muestra el último. El historial general antiguo queda consultable, pero ya no ofrece crear intentos nuevos desde la app ni se vincula automáticamente; su posible reutilización requerirá confirmación del usuario. | `docs/PHYSICAL_ASSESSMENT_DOMAIN.md` |
| EVAL-011 | 2026-09-29 | Evaluación | Implementada en desarrollo | El inicio comprueba por separado si cada preparación activa tiene una evaluación vinculada. Una evaluación de Tropa, Mejora FAS u otro programa no completa otra preparación. La evaluación configurable resuelve el programa desde la preparación activa, no desde un parámetro de URL. Esta comprobación indica si hay un intento guardado; todavía no acredita vigencia deportiva ni habilita la prescripción. | `docs/PHYSICAL_ASSESSMENT_DOMAIN.md` |
| EVAL-012 | 2026-09-29 | Evaluación | Integración visual y piloto FAS en desarrollo | Cada preparación tendrá un único recorrido visible de evaluación inicial y contexto de entrenamiento, compuesto por sus pruebas oficiales y las mediciones pertinentes. Una marca oficial de 2 km reciente y compatible puede iniciar una pauta provisional sin repetir la carrera ni copiar su puntuación; la ventana temporal es RUN-005. La pantalla común muestra marcas candidatas, disponibilidad, carrera reciente y salud. Solo Mejora FAS puede hoy publicar desde ella semanas de carrera. Permanecen las evaluaciones propias de Tropa, FAS y programas configurables sin trasladar puntos. | `docs/PHYSICAL_ASSESSMENT_DOMAIN.md` |
| PLAN-001 | 2026-09-24 | Planificación | Acordada | Fuerza y carrera aportarán propuestas especializadas, pero una única coordinación semanal resolverá disponibilidad, carga y preparaciones simultáneas. | `docs/ARCHITECTURE.md` |
| STR-001 | 2026-10-03 | Fuerza y rendimiento | Acordada; base editorial y persistencia en desarrollo | Javier confirma comenzar por el contrato deportivo y el catálogo a partir de sus dos textos, conservando su alcance completo. Se distinguen ejercicio/variante, objetivo, prescripción, ejecución y protocolo; se reutilizan los baremos y el ejecutor. Las 63 variantes tienen dominio compartido, pruebas y persistencia versionada en desarrollo. Las nuevas mediciones del ejecutor y reglas adaptativas siguen pendientes; la semana tendrá la coordinación única de PLAN-001. | `docs/CONTRATO_FUERZA_RENDIMIENTO_V1.md`, `docs/CATALOGO_FUERZA_RENDIMIENTO_V1.md` |
| STR-002 | 2026-10-03 | Datos deportivos | Implementada en desarrollo dentro del tramo autorizado | Los perfiles oficiales son inmutables por código/versión y opcionales en ejercicios de sistema. Solo ADMIN administra los vínculos; los ejercicios personales conservan el flujo simple. Los enlaces a pruebas requieren revisión expresa y compatibilidad de unidad/medición: un protocolo borrador cambiado invalida el enlace, un publicado lo conserva y una copia traslada el mismo vínculo al borrador nuevo. La lectura del deportista se limita a perfiles de ejercicios públicos o pruebas publicadas. Los 63 perfiles del catálogo están enlazados a ejercicios oficiales públicos; los dos vínculos CNP borrador son asociaciones opcionales de evaluación, sin duplicar baremos. | `docs/CONTRATO_FUERZA_RENDIMIENTO_V1.md` |
| STR-003 | 2026-10-03 | Fuerza y biblioteca | Corregida y reafirmada por Javier; biblioteca aplicada en desarrollo | El catálogo debe estar materializado en la aplicación como ejercicios propios de EntrenaOP, no solo como inventario de metadatos. Se han creado las 60 entradas pendientes, completando las 63 variantes públicas de sistema. El futuro motor de fuerza/rendimiento será general: no requiere CNP, oposición, programa ni prueba oficial. Los adaptadores de evaluación podrán aportar referencias comparables al motor; no definen su existencia ni controlan la disponibilidad de los ejercicios. La biblioteca y las mediciones especializadas del ejecutor son alcances distintos: publicar una variante no acredita que todos sus modos de registro estén implementados. | `docs/CONTRATO_FUERZA_RENDIMIENTO_V1.md`, `docs/CATALOGO_FUERZA_RENDIMIENTO_V1.md` |
| STR-004 | 2026-10-03 | Selección deportiva | Prioridad confirmada por Javier; reglas de selección pendientes | EntrenaOP prioriza mejorar las pruebas de la preparación activa. Un motor general no implica un plan genérico: el adaptador traduce las pruebas y protocolos del plan a objetivos deportivos, y el dominio selecciona ejercicios pertinentes a esos objetivos. Un objetivo específico de repeticiones o carga máxima puede aportar la misma entrada sin oposición. Los ejercicios complementarios son admisibles, pero no tienen prioridad por mejorar condición general. Falta una relación revisada objetivo–variante con función, condiciones y motivo; no se infiere transferencia por compartir músculos ni se codifica por el nombre de una oposición. | `docs/CONTRATO_FUERZA_RENDIMIENTO_V1.md` |
| STR-005 | 2026-10-03 | Autoría y motor | Reparto general confirmado por Javier; detalle e implementación pendientes | Javier respalda mantener la creación de programas en ADMIN y reutilizar estrategias deportivas. ADMIN configurará objetivos reconocidos y condiciones de las pruebas; las políticas versionadas relacionarán objetivos, variantes y dosis; el motor adaptará al usuario y un coordinador común encajará fuerza/carrera. Preferencias/exclusiones, flujo concreto y contrato de integración siguen por especificar. Un programa con objetivos compatibles no exige código nuevo; una capacidad no cubierta exige revisar su política. No interpretar texto libre como contrato ni confundir publicación de baremos con cobertura de entrenamiento. Las referencias públicas de producto orientan responsabilidades, sin acreditar sus algoritmos internos o eficacia deportiva. | `docs/CONTRATO_FUERZA_RENDIMIENTO_V1.md` |
| STR-006 | 2026-10-03 | Personalización deportiva | Criterio confirmado por Javier; primera simulación en STR-007 | La misma preparación puede producir variantes, dosis y evolución distintas según capacidad, experiencia, material, agenda y respuesta de cada usuario. La personalización debe tener un motivo deportivo explicable: no introducir diferencias aleatorias para aparentar exclusividad. Contextos equivalentes pueden recibir prescripciones iguales; compartir una rutina no sustituye el contexto, historial y adaptación de otra persona. El nuevo texto teórico se incorpora como material de revisión, no como fórmulas ya validadas: se separan evidencia, interpretación y política provisional versionada. | `docs/CONTRATO_FUERZA_RENDIMIENTO_V1.md` |
| STR-007 | 2026-10-03 | Primera estrategia | Cálculo experimental y revisión ADMIN implementados; dosis y activación pendientes | Javier autoriza investigar y comenzar la implementación; «minimotores» es solo un nombre informal. Se añade dominio puro y un laboratorio ADMIN para `push_up_reps_draft_v1`, que distingue práctica específica/apoyo calibrado, encaje temporal y adaptación según resultados comparables simulados. Las constantes de dosis son hipótesis pendientes de revisión, no reglas científicas aprobadas ni planes publicados. El ejecutor deja RIR/RPE reales ausentes hasta declaración expresa. Los doce recorridos, objetivos del programa, decisiones de servidor y coordinación completa siguen siendo requisitos para activar planificación real. | `docs/ESTRATEGIA_FLEXIONES_V1.md`, `docs/CONTRATO_FUERZA_RENDIMIENTO_V1.md` |
| STR-008 | 2026-10-03 | Recorrido y coordinación | Criterio de interfaz y automatización solicitado por Javier; diseño desarrollado, implementación pendiente | La preparación se configura mediante pasos breves con progreso y navegación atrás/continuar, contexto común capturado una vez y preguntas pertinentes a los objetivos y protocolos del programa. Los minutos que EntrenaOP destine a carrera/fuerza no los reparte manualmente el deportista: corresponden al coordinador común de PLAN-001, incluyendo sesiones completas, carga y recuperación. El laboratorio ADMIN conserva su función experimental. Los grupos de ejercicios desarrollan relaciones objetivo–variante revisadas; compartir patrón no implica equivalencia ni cobertura de entrenamiento. | `docs/CONTRATO_FUERZA_RENDIMIENTO_V1.md`, `docs/PHYSICAL_ASSESSMENT_DOMAIN.md` |
| STR-009 | 2026-10-03 | Cobertura general y módulos | Alcance reafirmado y bloques aclarados por Javier; contrato inicial implementado en STR-010, activación pendiente | Se diseña desde ahora la cobertura completa del catálogo y sus objetivos, no solo carrera/flexiones ni un algoritmo independiente por cada una de las 63 variantes. El recorrido avanza por bloques relacionados completos (carrera, empujes, tirones, isométricos, cuerda, saltos/agilidad…), con preguntas pertinentes y «Continuar», no por cada respuesta. Los módulos conservan entradas/protocolos propios y aportan propuestas y restricciones a un único coordinador; las reglas comunes se reutilizan y los apoyos se cuentan una vez. Javier aclara que carrera puede evolucionar para integrarse, conservando su comportamiento comprobado: no se congela ni se reescribe incidentalmente para uniformar pantallas. Cualquier cambio de comportamiento se explica y acuerda antes, con las regresiones pertinentes. Diseñar cobertura completa no acredita dosis, políticas o ejecutores ya disponibles para todas las pruebas. | `docs/CONTRATO_FUERZA_RENDIMIENTO_V1.md` |
| STR-010 | 2026-10-03 | Intercambio entre módulos | Contrato de dominio e integración experimental ADMIN implementados; coordinación y publicación pendientes | El núcleo compartido representa objetivos con tarea/protocolo, capacidad y bloque explícitos; separa representación de catálogo y cobertura adaptativa; recoge pendientes y propuestas versionadas sin omitir objetivos no cubiertos ni duplicar trabajo compartido. El ensayo de flexiones aporta su decisión mediante un adaptador que conserva dosis y versión experimental. Ningún estado de revisión autoriza publicación. No se modifica el motor ni el recorrido de carrera, sus funciones SQL o sus sesiones; su adaptador operativo queda pendiente. | `docs/CONTRATO_FUERZA_RENDIMIENTO_V1.md`, `docs/ESTRATEGIA_FLEXIONES_V1.md` |
| STR-011 | 2026-10-03 | Progresión y planificación deportiva | Planteamiento general respaldado por Javier; primera revisión ejecutable en STR-012 | Javier pide principios, progresión por resultado, mantenimiento/reducción, descarga y evolución temporal antes de ampliar dosis; tras la explicación respalda avanzar con esa base. Se conservan horizontes de 1/2/3/4/6/12 meses y bloques revisables, separando evidencia, interpretación y parámetros operativos. La revisión usa fuentes pertinentes de distintas instituciones, incluidos entrenamiento militar y CrossFit; ACSM no es fuente exclusiva ni PubMed un método deportivo. El acuerdo general no convierte constantes provisionales en óptimas ni modifica carrera. | `docs/MODELOS_PROGRESION_FUERZA_RENDIMIENTO_V1.md` |
| STR-012 | 2026-10-03 | Progresión y recorrido ADMIN | Implementada como revisión experimental; planificación real pendiente | Dominio puro compartido para progresión de repeticiones, doble progresión carga/repeticiones y segundos isométricos desde dosis de trabajo calibradas. Dos exposiciones recientes comparables permiten cambiar una serie; dificultad repetida reduce o pide recalibrar, datos insuficientes mantienen, y se respetan variante/protocolo, material, fechas, esfuerzo y contexto. ADMIN ofrece un laboratorio por bloques con ejemplos de flexiones, dominadas, plancha, suspensión y banca, respuestas conservadas y objetivos sin dosis visibles. Parámetros experimentales explícitos y versionados; no infiere RM ni dosis desde máximos oficiales. No publica, coordina carrera/fuerza ni implementa evolución mensual. | `docs/MODELOS_PROGRESION_FUERZA_RENDIMIENTO_V1.md`, `docs/CONTRATO_FUERZA_RENDIMIENTO_V1.md` |
| PLAN-002 | 2026-09-29 | Planificación | Implementada parcialmente en desarrollo | ADMIN vincula el módulo `running_2000m_v1` a una prueba de programa borrador declarada como carrera continua de 2.000 m, cronometrada en segundos y con mejor marca baja. El vínculo no comparte baremos ni marcas entre programas y todavía no genera semanas. La tarjeta informativa del vínculo se retiró de la app del deportista hasta que exista una acción real. Tropa y Mejora FAS conservan sus recorridos independientes. | `docs/RECORRIDO_CARRERA_2K.md` |
| PLAN-003 | 2026-09-29 | Planificación | Acordada | El plan automático de usuarios ordinarios no depende de un entrenador ni del modo Pro. La bandera existente de lesión o limitación es un bloqueo de seguridad de la prescripción automática, no una solicitud de aprobación a un profesional de EntrenaOP. Su nombre técnico y el flujo de reanudación quedan pendientes de revisión. | `docs/RECORRIDO_CARRERA_2K.md` |
| PLAN-004 | 2026-09-30 | Planificación | Contrato de lectura ampliado en desarrollo | El lector de referencias de 2 km recibe una preparación activa y devuelve mediciones candidatas con programa, intento, fecha, protocolo si se conoce y versión de baremo; no recibe puntos oficiales como ritmo. Lee evaluación oficial y control de Tropa, evaluación periódica ligada a Mejora FAS y pruebas vinculadas por ADMIN al módulo `running_2000m_v1` en programas configurables. Los catálogos oficiales antiguos no conservan versión de protocolo deportivo: el dato queda ausente, sin inventarlo. RUN-005 clasifica la antigüedad y la selección del intento; la dosificación prescriptiva sigue pendiente. | `docs/RECORRIDO_CARRERA_2K.md` |
| PLAN-005 | 2026-09-30 | Planificación | Entrada elegida implementada en desarrollo | El usuario elige expresamente un intento de carrera de su preparación. La selección conserva origen e identificador, no copia segundos ni puntos. En cada lectura se resuelve el intento y se comprueban ventana 30/45, continuidad confirmada cuando procede, cuatro semanas actuales, interrupciones y molestias. Una selección guardada puede dejar de ser utilizable sin borrar el historial. La RLS limita lectura y cambios al propietario y a preparaciones activas para escribir. Estar lista como entrada no equivale a una semana publicada. | `docs/RECORRIDO_CARRERA_2K.md` |
| PLAN-006 | 2026-09-30 | Planificación | Vista previa general y piloto FAS en desarrollo | La propuesta usa marca elegida y contexto actual. Con continuidad y espacio suficiente incluye una calidad controlada y el resto fácil; de otro modo, solo fácil o retorno gradual. Limita minutos por carga reciente y disponibilidad, reserva fuerza y evita días ocupados. La intensidad es por esfuerzo, sin deducir ritmo del 2 km. Fuera de FAS sigue siendo una vista previa local que no crea agenda; FAS calcula y publica en servidor según PLAN-007/008. | `docs/RECORRIDO_CARRERA_2K.md` |
| PLAN-007 | 2026-09-30 | Planificación | Piloto FAS implementado en desarrollo | Cero carrera en las cuatro semanas no equivale a ser principiante. Se pregunta por minutos actuales de carrera cómoda (valor ausente distinto de cero) y se distingue retorno de inicio. En FAS, con cuatro semanas de cero y capacidad declarada de al menos 30 min, la primera semana ofrece hasta dos carreras fáciles separadas; con 15 min, caminar/trotar. Sin capacidad declarada no pauta. El formulario reutiliza la duración normal del perfil, pide días concretos y deja ajustes por día y reservas de fuerza en una sección desplegable. La marca de 2 km se conserva separada de la tolerancia semanal. Es dosis piloto, no equivalencia fisiológica validada. | `docs/RECORRIDO_CARRERA_2K.md` |
| PLAN-008 | 2026-09-30 | Planificación | Piloto FAS implementado en desarrollo | El servidor publica semanas y conserva entrada, referencia, política y motivos en `running_week_decisions`, con sesiones de agenda y plantillas del ejecutor existente. Al calcular la siguiente semana cerrada: una sesión difícil mantiene carga; dos por dificultad, RPE alto o duración inferior al 70 % reducen; una semana completa y tolerada progresa una variable. Falta de tiempo no se cuenta como sobrecarga y una semana incompleta mantiene; molestias detienen. La semana publicada es idempotente y el historial no se reescribe. Es v1 para carrera FAS; faltan fuerza y coordinación multideporte. | `docs/RECORRIDO_CARRERA_2K.md` |
| PLAN-009 | 2026-09-30 | Planificación | Corrección v2 aplicada en desarrollo | Javier aclaró que los minutos de las cuatro semanas son carga realmente corrida y los 45 minutos de un día disponible son capacidad de agenda, no un límite semanal. El piloto FAS v2 toma la carga histórica como punto de partida: con dos días y 50 minutos recientes, 45 minutos disponibles por día y 60 minutos cómodos propone dos carreras fáciles de 30 minutos, sujetas a revisión tras ejecutarlas. Si una semana v1 ya publicada comprimió esos datos en una sola carrera y hubo una sesión difícil, la siguiente recupera dos salidas de 25 minutos sin añadir intensidad. La dosis es criterio conservador de producto, no un porcentaje de progresión universal respaldado por evidencia. Las decisiones publicadas conservan su versión. La entrada explica explícitamente que los minutos históricos son el total semanal y muestra la propuesta antes de publicar. | `docs/RECORRIDO_CARRERA_2K.md` |
| PLAN-010 | 2026-09-30 | Planificación | Simulación aplicada en desarrollo | Una semana FAS ya publicada conserva las sesiones y ejecuciones que generó. El deportista puede calcular una simulación de semana inicial con la política vigente y su contexto actual para comparar reglas sin escribir ni reemplazar historial. El cálculo normal y la simulación comparten el motor servidor; la simulación ignora únicamente la decisión y las sesiones automáticas de esa misma preparación y semana. Su resultado no predice la adaptación posterior a sesiones registradas. | `docs/RECORRIDO_CARRERA_2K.md` |
| PLAN-011 | 2026-10-01 | Planificación | Simulación de adaptación implementada en desarrollo | El deportista puede prever la semana posterior a su última semana FAS publicada cuando todas sus sesiones tienen estado final. La vista usa el mismo motor y los resultados realmente registrados, pero omite únicamente la espera cronológica hasta el cierre; no guarda decisiones ni sesiones y no habilita su publicación anticipada. Si se modifican registros o contexto antes del cierre, la propuesta real puede cambiar. | `docs/RECORRIDO_CARRERA_2K.md` |
| PLAN-012 | 2026-10-01 | Planificación | Salvaguarda v3 aplicada en desarrollo | Un RPE final de 8 o más en carrera fácil impide progresar esa semana; dos sesiones difíciles reducen minutos, conservando la frecuencia mientras haya días disponibles. Si el esfuerzo persiste en la dosis mínima, el motor pide actualizar el contexto tras las ejecuciones en vez de repetir o recortar el plan indefinidamente. No deduce por qué fue difícil ni prescribe tratamiento. Las semanas ya publicadas mantienen su versión. | `docs/RECORRIDO_CARRERA_2K.md` |
| PLAN-013 | 2026-10-01 | Planificación e IA | Acordada; modelo de lenguaje aplazado | La prioridad es un motor deportivo propio, versionado y comprobable, sin API externa facturada por cada planificación ni requisito de GPU. Un modelo de lenguaje queda fuera del bloque actual; no es necesario para seleccionar y adaptar sesiones. Se conserva el ejecutor existente. | `docs/ESPECIFICACION_CEREBRO_CARRERA_2K.md` |
| PLAN-014 | 2026-10-01 | Planificación | Corrección v4 aplicada en desarrollo | En el piloto FAS, dos semanas de carrera fácil completadas y toleradas permiten introducir una única calidad controlada de 4 × 2 min cuando hay al menos dos salidas y cabe una sesión de 32 min; el resto sigue fácil. Es una regla provisional de producto, no un umbral fisiológico validado. Se conserva el bloqueo por salud y esfuerzo alto. Los tramos publicados de esa calidad suman ahora la duración anunciada. Esta corrección no constituye aún el selector E/T/V/S/R ni decide entre series de 200 y 400 m. Las semanas anteriores mantienen su versión. | `docs/RECORRIDO_CARRERA_2K.md` |
| PLAN-015 | 2026-10-01 | Planificación | Catálogo piloto v5 aplicado en desarrollo | El servidor identifica cuatro variantes versionadas y conserva la variante e intención de cada sesión nueva. Dos calidades 4 × 2 completadas y toleradas en ocho semanas, una semana previa que progresa y al menos 36 min de capacidad y agenda permiten pasar a 5 × 2, añadiendo una repetición sin subir ritmo ni reducir recuperación. La sesión se materializa en el ejecutor existente y se comprueba la suma de tramos. Es una hipótesis deportiva provisional; aún faltan parciales comparables y el selector E/T/V/S/R. Las decisiones previas mantienen su versión. | `docs/ESPECIFICACION_CEREBRO_CARRERA_2K.md` |
| PLAN-016 | 2026-10-01 | Planificación | Salvaguarda v6 aplicada en desarrollo | Para progresar de 4 × 2 a 5 × 2, cada una de las dos calidades anteriores debe conservar los cuatro tramos de dos minutos completados. El RPE final y el 70 % de duración total por sí solos no acreditan esos tramos. La v6 no deduce todavía la intensidad real ni selecciona estímulos T/V/S/R. | `docs/ESPECIFICACION_CEREBRO_CARRERA_2K.md` |
| PLAN-017 | 2026-10-01 | Planificación | Acordada; especificación en curso | El documento deportivo de Javier con 26 puntos es la guía completa para diseñar el cerebro de 2 km, no una lista informal de ejemplos. Las v5/v6 son un piloto técnico, no el algoritmo deportivo final. Antes de ampliar la política de sesiones se resolverán de forma revisable los estímulos, escalado, mesociclos, descargas, adaptación por respuesta y casos longitudinales; los entrenos aportados por Javier se incorporarán como candidatos con finalidad, dosis y límites explícitos. | `docs/MATRIZ_CEREBRO_CARRERA_2K.md` |
| PLAN-018 | 2026-10-01 | Planificación | Acordada; pendiente de contrato operativo | Las sesiones de carrera se incorporarán a un catálogo interno con finalidad, requisitos, dosis y límites. El motor elegirá según el estado y la respuesta del corredor, no por el número de la sesión. 3 × 800 m y el 2 km fraccionado requieren tolerancia previa a trabajo específico; no son sesiones de entrada. La cantidad y el criterio exactos de esa tolerancia siguen pendientes de validación. | `docs/CATALOGO_CANDIDATO_CARRERA_2K.md` |
| PLAN-019 | 2026-10-01 | Planificación | Acordada | Las marcas, semanas y sesiones actuales usadas para probar el piloto son ficticias o históricas de ensayo y Javier autoriza descartarlas si el diseño lo necesita. Su conservación no condiciona la arquitectura deportiva. Esta autorización no implica borrarlas de inmediato ni afecta a la separación entre entornos; cualquier migración debe ser explícita y verificable. | `docs/ESPECIFICACION_CEREBRO_CARRERA_2K.md` |
| PLAN-020 | 2026-10-01 | Carrera | Implementación v1; calibración provisional | Un único motor determinista de servidor sin LLM, GPU ni API de pago. Catálogo E/T/V/S/R, evidencias por intención, fases, descarga y simulación longitudinal. Retira selectores Dart y sustituye la política FAS v6 para decisiones nuevas; reutiliza agenda y ejecutor. Meta libre o explícita; margen oficial y adaptadores de otros programas pendientes. Detalle, constantes y límites en la especificación ejecutable. | `docs/MOTOR_CARRERA_2K_V1.md` |
| PLAN-021 | 2026-10-01 | Carrera | Implementada en desarrollo; calibración provisional | FAS es un caso de ensayo: cualquier programa con módulo 2 km y referencia propia compatible usa el mismo motor de servidor y ejecutor. Se añaden objetivos con umbral propio y margen explícito. Datos incompletos no son inactividad. RPE alto repetido sin dificultad objetiva mantiene volumen y pide aclarar la escala; no lo reduce automáticamente. La salida de reducción por dificultad consolida primero la dosis reducida. Laboratorio de 1.573 semanas, sin atribuir mejora humana a la simulación. | `docs/MOTOR_CARRERA_2K_V2.md` |
| PLAN-023 | 2026-10-01 | Carrera | Implementada en desarrollo; supervisión visual pendiente | La experiencia de series previa se declara por número de semanas recientes y se audita, pero no sustituye ejecuciones verificadas ni abre dos calidades por sí sola. El RPE alto persistente se explica con una referencia conversacional breve. El deportista puede reiniciar expresamente el plan automático de una preparación tras dos confirmaciones; se borran sus sesiones y resultados automáticos, se conservan marcas, contexto y sesiones personales, y se rechaza si hay una ejecución en curso. Las tarjetas completadas abren el historial existente. | `docs/MOTOR_CARRERA_2K_V5.md` |
| PLAN-025 | 2026-10-02 | Carrera | Aclaración de interfaz implementada; criterio deportivo sin cambios | Una fecha de prueba lejana se conserva como objetivo real. A partir de más de 365 días, la preparación aclara que el motor decide carrera semana a semana con datos actuales; no promete un plan fijo hasta esa fecha ni impone un límite nuevo al calendario. Se comprueba la propuesta semanal con fecha de 2029. El horizonte superior a un año sigue sin validación longitudinal. | `docs/RECORRIDO_CARRERA_2K.md` |
| WEB-001 | 2026-09-28 | Presencia web | Implementada | `entrenaop.es` sirve por ahora una página HTML estática de presentación y política de privacidad desde Hostinger, separada de las aplicaciones Flutter. El acceso futuro al panel administrativo y la integración Garmin se decidirán e implementarán aparte. | `docs/ARCHITECTURE.md` |
| WEB-002 | 2026-09-28 | Presencia web | Acordada | La web pública de EntrenaOP será la puerta de entrada a la aplicación del deportista y a espacios diferenciados para administración y entrenadores. Cada espacio podrá desplegarse de forma independiente bajo el mismo dominio, con permisos propios; las direcciones concretas y el acceso unificado se definirán al implementarlos. | `docs/ARCHITECTURE.md` |
| WEB-003 | 2026-10-09 | Presencia web | Borrador local | Javier pide una web minimalista que explique la app, anuncie iPhone y Android y muestre futuros accesos para administración y entrenadores. La propuesta queda en `website/next/`, sin publicación; los accesos permanecen desactivados hasta tener destinos públicos y permisos verificados. | `docs/ARCHITECTURE.md` |
| WEB-004 | 2026-10-16 | Presentación pública del producto | Acordada; rediseño local | Javier confirma que la futura web se presentará con la app preparada para su lanzamiento. Debe explicar la propuesta general para opositores, personal de las FAS de cualquier ejército, Guardia Civil y ascensos, sin convertirse en un catálogo de programas ni describir el estado de implementación de cada uno. Diseño deportivo y minimalista inspirado en Calisteniapp y Kotcha, con identidad propia y capturas de EntrenaOP. Se mantiene el trabajo en local. | `docs/WEBSITE.md` |
| WEB-007 | 2026-10-31 | Presentación de deportistas y Trainer | Maqueta local en pruebas | Javier pide actualizar la web con dos recorridos: app del deportista y oferta para entrenadores. La página Trainer enlaza el registro, login y contratación existentes; muestra los tres niveles y cinco tramos del borrador comercial, más directorio opcional de 4,90 EUR/mes en Básico. Precios y prestaciones orientativos, pendientes de cierre. No se duplica el portal ni se activa un catálogo comercial nuevo, cobros reales o algoritmo profesional. | `docs/WEBSITE.md`, `docs/TRAINER_PRICING_DRAFT.md` |
| WEB-008 | 2026-10-31 | Vídeo de presentación | Implementado y revisado en local | Javier autoriza grabar las pantallas reales con alumnos ficticios, sin publicar, y pide mejorar el contenido mostrado. Clip de deportista de 34,75 s con sesión activa y calculadoras; Trainer de 32,75 s con retratos generados, calendario poblado, recetas y resultados por serie. Demos aisladas en memoria; sin cuentas, datos ni cobros en Dev/producción y sin alterar rutas o Cubits de producto. Grabación reproducible del motor Flutter y exportación H.264 local. | `docs/WEBSITE.md` |
| WEB-009 | 2026-10-31 | Presentación de herramientas gratuitas | Implementado y revisado en local | Javier pide destacar las calculadoras FAS y de ritmos como gratuitas. La portada añade un bloque con capturas reales, explicación y enlaces a sus escenas del vídeo. Ambas están incluidas en Free conforme al reparto vigente; no requieren Pro, pero se utilizan dentro de la app con una cuenta. No se duplican cálculos en el HTML ni se prometen herramientas anónimas en la web. | `docs/WEBSITE.md` |
| WEB-010 | 2026-10-31 | Estilo, pista y dispositivos en la web | Foto y dispositivos vigentes; tarjetas corregidas por WEB-011 | Javier conserva los textos y pide recuperar la pista, inspirarse en el desplazamiento de Kotcha y explicar Garmin/Apple Watch. La foto vuelve a portada junto al vídeo. El bloque presenta el recorrido de sesión al reloj y revisión de datos, con acceso conforme a INT-006/INT-023 y sin promesa universal ni otros fabricantes. Javier descarta después las tarjetas grandes apiladas; WEB-011 sustituye ese tratamiento visual. No cambia el reparto comercial ni se publica. | `docs/WEBSITE.md` |
| WEB-011 | 2026-10-31 | Movimiento de objetos y densidad visual | Implementado y revisado en local | Javier concreta el movimiento con una grabación: objetos que se reúnen con perspectiva al bajar y se separan al volver. Recuperar las tres columnas compactas, conservar el bloque Garmin y aplicar el movimiento al móvil/elementos de la app y a la portada con pista y vídeo. Poses 3D, escala, opacidad y desenfoque con scroll nativo, sin fijar secciones ni añadir espacio vacío; alternativa estática con movimiento reducido o sin JavaScript. Se conservan textos, fotografía, vídeos y condiciones comerciales. | `docs/WEBSITE.md` |
| WEB-012 | 2026-10-31 | Movimiento en la presentación de Trainer | Implementado y revisado en local | Javier pide extender el montaje de objetos a entrenadores conservando los textos. La ventana del portal entra con perspectiva y piezas de alumnos, planificación y seguimiento que se recogen para despejar el vídeo. Una segunda escena reúne agenda profesional y móvil del alumno. El portal se mantiene estable al consultar sus controles y en móvil; precios, altas y FAQ conservan su HTML y el reparto provisional. Scroll nativo, alternativa estática y sin publicación. | `docs/WEBSITE.md` |
| WEB-013 | 2026-12-29 | Privacidad del titular | Acordada | Excluir domicilios particulares de la publicación y usar el correo del proyecto. Mantener la web en borrador hasta resolver la identificación obligatoria. Revisar por separado los datos públicos de las tiendas. | docs/WEBSITE.md |

## STR-013 · 03/10/2026 · Edición de series y siguiente frontera

Implementada en ADMIN. Javier revisa el laboratorio y descarta introducir
varias series en una cadena de números separados por espacios. Cada serie
tiene su campo numérico, unidad y controles para añadir/quitar, conservando
los valores entre bloques. No cambia dosis ni reglas deportivas. El siguiente
tramo sigue siendo el enlace de prescripción/referencia/resultados reales,
antes de activar planificación conjunta. La inspección localizada encuentra
pendientes de identidad de protocolo/montaje, validez técnica y conservación
del esfuerzo ausente en correcciones del historial. Detalle:
`docs/MODELOS_PROGRESION_FUERZA_RENDIMIENTO_V1.md` y
`docs/CONTRATO_FUERZA_RENDIMIENTO_V1.md`.

## STR-014 · 03/10/2026 · Explicar la referencia y el esfuerzo

Javier señala que no se entiende qué ejecución se pide para obtener la
referencia. ADMIN explica ahora repeticiones realizadas y margen estimado
(RIR), con un ejemplo y distinción entre objetivo y declaración real. El
recorrido del deportista debe enseñar el concepto antes del registro y
ofrecer ayuda durante este; el esfuerzo desconocido permanece ausente.
Pedir RIR 3 no demuestra haberlo alcanzado ni permite aplicar esa escala a
isometrías. La calibración real sigue pendiente; esta entrega aclara el
ensayo sin modificar dosis. Detalle:
`docs/MODELOS_PROGRESION_FUERZA_RENDIMIENTO_V1.md`.

## STR-015 · 03/10/2026 · Alcance de asistencia técnica por cámara

Alcance acordado; viabilidad práctica e implementación pendientes. Javier
limita la asistencia por cámara en Android e iOS a flexiones y plancha, para
detectar recorrido incompleto y compensaciones visibles en flexiones, y
pérdida de postura en plancha. El resto de ejercicios queda fuera de este
alcance. No se ha elegido SDK ni cerrado umbrales, protocolo de captura o
tratamiento del tiempo/repeticiones dudosos. Detalle y propuesta de validación:
`docs/CONTRATO_FUERZA_RENDIMIENTO_V1.md`.

## STR-016 · 03/10/2026 · Registro explícito y comparabilidad v2

Implementado como revisión experimental de ADMIN. El laboratorio sustituye
la selección de respuestas prefabricadas por ejecuciones editables con fecha,
instantánea de dosis original y resultados declarados por serie. Mantiene
ausencia de repeticiones/segundos, técnica, RIR, carga, tolerancia y motivo;
los ejemplos se cargan mediante una acción explícita. El dominio
`performance_progression_draft_v2` exige confirmar condiciones comparables y,
en carga/repeticiones, kilos reales compatibles por serie (y masa corporal
cuando corresponda), antes de atribuir mejora o dificultad a la dosis. Las
referencias v1 no se reinterpretan. No modifica carrera, SQL ni resultados
guardados del deportista. El enlace del ejecutor/servidor sigue pendiente.
Detalle: `docs/MODELOS_PROGRESION_FUERZA_RENDIMIENTO_V1.md` y
`docs/CONTRATO_FUERZA_RENDIMIENTO_V1.md`.

## STR-017 · 03/10/2026 · Cierre operativo de fuerza y coordinación

Implementado en desarrollo el recorrido integrado: contexto y referencias reales,
política de servidor `performance_v1_1`, coordinación con `running_2k_v5`,
publicación transaccional, ejecutor, historial y adaptación semanal. ADMIN
configura la estrategia por prueba; FAS/Tropa tienen adaptadores de catálogo.
Dosis y tareas conservan versiones y evidencia original. La coordinación limita
subidas simultáneas por región, cuenta una vez trabajo compartido y reserva
la agenda de otras preparaciones. No altera retrospectivamente decisiones ni
convierte pruebas de software en eficacia deportiva. El optimizador conjunto
de todos los programas activos sigue fuera de esta versión; los parámetros
numéricos requieren seguimiento. Contrato, validaciones y límites:
`docs/MOTOR_FUERZA_RENDIMIENTO_V1.md`.

## STR-018 · 04/10/2026 · Correcciones del recorrido observado por Javier

El vídeo evidencia `LocaleDataException` al presentar días en español: una
propuesta calculada no podía mostrarse. Se corrige la presentación y se añade
una regresión con sesiones, sin preparar artificialmente el locale en el test.
Una serie o intento basta para calibrar: no tiene descanso entre series; el
servidor conserva cero como ausencia de intervalo. Con varias series sigue
exigiendo el descanso real. Plancha explica segundos y postura, sin pedir RIR
de repeticiones. El protocolo seleccionado identifica condiciones estándar;
los cambios de material/superficie son opcionales, salvo variantes que necesitan
altura de apoyo, asistencia o instrumento para ser comparables.

Javier pide recalcular sin reiniciar toda la preparación. Implementadas vista
previa y sustitución explícita de la última semana publicada todavía sin
empezar: conserva decisiones, plantillas y vínculos anteriores, marca la
decisión sustituida y cancela sus pendientes al guardar otra. No sustituye
semanas con ejecuciones, sesiones omitidas/pasadas o decisiones posteriores
dependientes. Publicación atómica, comparación de propuesta, candados e
idempotencia; no cambia reglas deportivas de `running_plan_v5`. El acceso común
sirve también para solo carrera. La preparación tiene un único acceso; desde
él, carrera muestra marca/cuestionario y vuelve a la propuesta conjunta.
La ruta antigua se conserva para compatibilidad. Detalle y verificación en
`docs/MOTOR_FUERZA_RENDIMIENTO_V1.md`.

## STR-019 · 04/10/2026 · Revisión de sesiones reales y banco deportivo aportado

Javier rechaza la prescripción observada: calentamiento poco accionable,
circuito completo usado como entrenamiento general, referencia de capacidad
reutilizada como dosis y continuación semanal poco comprensible. La revisión
confirma que `performance_v1_1` copia la dosis declarada y adapta cifras; no
implementa todavía la selección de estímulos y descomposición de tareas descrita
en el contrato. STR-017 acredita integración técnica, **no cierra la programación
deportiva completa**. No inferir máximos sumando repeticiones y RIR, ni interpretar
retroactivamente referencias antiguas ambiguas como máximos válidos.

Corregidos en desarrollo los campos pertinentes del ejecutor, las explicaciones,
el acceso desde agenda con semana concreta y la oferta de la siguiente semana
sin publicar. Calentamiento `warm_up_v1_1`: guía vinculada al trabajo, conservada
en la instantánea de ejecución; mantiene la reserva aproximada de siete minutos.
Nuevos campos opcionales del protocolo declaran estímulos y penalizaciones;
las correcciones de resultados antiguos preservan sus datos adicionales.
Estos cambios **no sustituyen las dosis de `performance_v1_1`** ni automatizan
la publicación de nuevas semanas. Carrera v5 conserva sus reglas.

Recibidos y conservados los dos textos de 40 propuestas y composición modular.
Son material de revisión, no instrucciones operativas ni políticas aprobadas.
Se distingue estímulo elemental, receta compuesta, sesión y semana. La revisión
de porcentajes, entradas, duplicación de carga, temporización, priorización,
progresión, puesta a punto y evidencia queda en
`docs/MODELOS_PROGRESION_FUERZA_RENDIMIENTO_V1.md`.
Único siguiente tramo: cerrar ese banco parametrizable y las entradas de
capacidad/dosis antes de sustituir el selector deportivo de servidor.

## STR-020 · 04/10/2026 · Banco V2 y aprovechamiento de propuestas anteriores

Javier aporta la V2 y propone conservar lo útil del banco anterior. Se registra
como recomendación pendiente de cierre deportivo un único banco normalizado:
V2 como base editorial candidata, fichas anteriores como procedencia y recetas
reutilizables, sin sumar automáticamente 80 alternativas ni activar porcentajes
descartados. Se distingue resultado oficial, capacidad, serie realmente ejecutada,
dosis propuesta, estímulo y receta. Adaptar con resultados significa aplicar
reglas explicables y versionadas; no aprender reglas fisiológicas autónomas.

La V2 mejora la separación de estímulos y dosis, pero no cierra temporización,
entradas por capacidad, progresión, carga compartida ni modelos ausentes de
dominadas/suspensión/cuerda/RM. No se han aprobado o activado sus dosis.
Correspondencias, límites y fuentes contrastadas:
`docs/MODELOS_PROGRESION_FUERZA_RENDIMIENTO_V1.md`.
Sigue el tramo único de STR-019: banco parametrizable, contrato de entradas y
selector deportivo de servidor, conservando las reglas actuales de carrera.

### PLAN-022 · 01/10/2026 · Selección de carrera y disponibilidad


Implementada en desarrollo; calibración provisional. Redistribuir minutos y probar calidad
compatible antes de sustituirla por fácil. Recomendar disponibilidad sin
sobrescribirla ni confundirla con carga tolerada. Entrada alcanzable a dos
calidades con historial, dosis y recuperación, manteniendo parámetros
provisionales explícitos. No añadir caras como regulador de carga. El CSV
personal es ilustrativo. Aplazar el comparador HTML de días hasta corregir y
verificar la selección. Detalle: `docs/MOTOR_CARRERA_2K_V3.md`.

Actualización del mismo día: Javier pide regenerar el visor existente con v3.
Se mantienen los 13 perfiles y seis horizontes; esto no adelanta la ampliación
del comparador 2/3/4/5 días. La recomendación de 45 minutos expresa margen para
sesiones completas, no una garantía de mayor beneficio.
En la interfaz, la elección de 45 min lleva la etiqueta «recomendado» y la
explicación contigua se reduce a una frase breve; 30 min sigue siendo elegible.

### PLAN-023 · 01/10/2026 · Entrada gradual a dos calidades

Implementada en desarrollo como `running_2k_v4`. Al pasar a dos sesiones de
calidad se puede repartir trabajo ya tolerado entre dos variantes completas
T 2×4 y V 3×2 antes de exigir T 2×5 + V 4×2. Mantener la cota de trabajo,
exposiciones y recuperación de PLAN-022; no inferir tolerancia por la marca.
Los valores concretos son calibración provisional. Detalle:
`docs/MOTOR_CARRERA_2K_V4.md`.

### PLAN-024 · 01/10/2026 · Progresión fácil tras mantener dos calidades

Implementada en desarrollo como `running_2k_v5`. Mantener dos calidades con
familia, dosis y factor de ritmo iguales a la semana anterior no cuenta como
una progresión nueva. Si la respuesta fue buena y cabe en la agenda, se pueden
añadir cinco minutos a una salida fácil. Una nueva segunda calidad o cambio
de dosis o ritmo sí consume la progresión de esa semana. No se altera el
historial v4. Detalle: `docs/MOTOR_CARRERA_2K_V5.md`.

## STR-021 · 04/10/2026 · Selección v2 y sesiones conjuntas

Javier encarga completar el recorrido con referencias explícitas, banco
reutilizable, coordinación real y lenguaje comprensible. Aplicados en desarrollo
selector v2 y coordinador v2.1. Las referencias ambiguas se aclaran; no se
convierten en máximos ni dosis. Formatos cortos y reducciones de frecuencia son
explícitos. Se cubren objetivos antes de segundas exposiciones o apoyos.

Los días mixtos son una sesión con preparación compartida. Carrera v5 conserva
cálculo y tramos; su adaptador lee sus resultados y esfuerzo específico, sin
confundirlos con esfuerzo global mixto. La interfaz recoge datos por pasos y
tiempos legibles. El laboratorio local v1 de ADMIN queda como histórico.

Las referencias con carga conservan las repeticiones realizadas, aunque estén
fuera del rango que luego prescribe el servidor. La práctica técnica de
capacidad baja pide calidad, sin exigir un RIR numérico incompatible.

Migraciones `20261004003000` a `20261004006000`, solo desarrollo. Contrato,
parámetros operativos, evidencia, ejemplos y límites:
`docs/MOTOR_FUERZA_RENDIMIENTO_V2.md`. Sustituir el selector v1 no certifica
eficacia deportiva ni autonomía avanzada de cuerda/reactividad sin calibración.

## STR-022 · 04/10/2026 · Programa adaptativo y controles con propósito

Javier confirma un recorrido de programa, con fecha, metas y punto de partida;
carrera como bloque condicional y disponibilidad común. Autoriza preparar la
siguiente semana al resolver todas las sesiones, usando los resultados reales,
sin un calendario de semanas futuras que el usuario deba construir.

Rechaza imponer controles por periodicidad fija. Seguimiento, control específico,
descarga y puesta a punto son decisiones distintas. Cada control debe justificar
su utilidad, protocolo, coste y oportunidad; una transición de fase no obliga a
un máximo. Los parámetros operativos no se presentan como leyes científicas.

Implementación y límites verificables (incluida la selección automática de
controles todavía pendiente): `docs/PROGRAMA_ADAPTATIVO.md`. No cambia el motor
de carrera v5 ni convierte las nuevas metas de fuerza en capacidades observadas.
Aplicadas y verificadas en desarrollo las migraciones `20261004007000` a
`20261004009000`; recorrido de programa y continuidad automática operativos.

## STR-023 · Programa automático, no calculadora semanal · 04/10/2026

Javier reafirma el recorrido original: alta con objetivo, fecha y punto de
partida; sesiones prescritas; registro real; adaptación y continuación sin
recalcular semanas ni elegir un modo manual. La prueba adelantando ejecuciones
es válida para detectar fallos del recorrido; se reproduce con reloj de pruebas,
sin alterar el calendario real ni añadir un modo de simulación al deportista.

Se distinguen estrategias deportivas, coordinador de carga/agenda y gestor del
programa. Son responsabilidades del mismo servidor, no nuevos servicios ni
algoritmos duplicados en Flutter. Un programa iniciado abre su seguimiento;
el cuestionario queda para el alta o cambios. Inicio y agenda recuperan la
continuación y muestran el motivo de espera o revisión. Los enlaces antiguos de
cálculo exclusivo de carrera remiten al programa común. Fecha lejana conservada
según PLAN-025. Elimina la activación opcional de continuidad en programas ya
publicados y el acceso «Preparar esta semana» desde días vacíos.

Implementación y comprobaciones: `docs/PROGRAMA_ADAPTATIVO.md`. No confundir
la corrección del ciclo con el cierre deportivo de controles y metas numéricas.

## STR-024 · Cambiar datos y reiniciar ensayos son acciones distintas · 04/10/2026

Javier necesita aplicar sus nuevas entradas y volver a empezar los ensayos
completados por adelantado. Guardar datos conserva los entrenamientos realizados.
Si la última semana aún no tiene sesiones iniciadas, realizadas, omitidas o
pasadas, se puede revisar una propuesta nueva y sustituirla explícitamente;
la continuidad ordinaria sigue siendo automática. El servidor decide si esa
revisión es admisible, usando el mismo contrato que la publicación.

Se incorpora un reinicio administrativo de ensayos, visible en desarrollo:
requiere propietario, permisos de administrador y escribir `REINICIAR`. Borra
solo semanas, sesiones y ejecuciones automáticas de esa preparación, incluidas
revisiones y sesiones canceladas al combinar fuerza y carrera. Conserva entradas
actuales, marcas de pruebas y sesiones personales. Rechaza sesiones en curso y
plantillas reutilizadas fuera del programa. Después revisa una primera propuesta
antes de reactivar. No se ejecuta sobre los registros de Javier durante la tarea.

Implementación, permisos y comprobaciones: `docs/PROGRAMA_ADAPTATIVO.md`.
No es un modo manual de planificación ni cambia las dosis deportivas.

## STR-025 · Identidad de preparación y convivencia pendiente · 04/10/2026

Javier confirma que está probando FAS y pide resolver la aparición de Tropa en
su recorrido. Cambiar de preparación debe renovar pantallas, cuestionarios y
controladores asociados a su identificador; no reutilizar datos de la anterior.
La regresión se reproduce con el router real y preparaciones ficticias. Corrección
y comprobaciones: `docs/PROGRAMA_ADAPTATIVO.md`.

Archivar una preparación personal no elimina el programa del catálogo, sus
pruebas ni baremos. En esta tarea no se archiva ninguna preparación de Javier
ni se borran sus marcas. La propuesta de pausa reanudable y un único programa
generador de sesiones se confirma posteriormente en STR-026 y se implementa
con STR-027; no formaba parte de esta corrección de identidad.
La convivencia con prescripciones simultáneas requiere coordinación global;
los progresos separados por preparación no equivalen a esa coordinación.

## STR-026 · Pausar y retomar conservando el progreso · 04/10/2026

Javier acepta conservar varias preparaciones personales y tener una sola
generando entrenamientos. Activar otra pausa la anterior; retomarla pausa la que
esté activa. Se conservan objetivos, referencias, marcas, decisiones y resultados
propios de cada preparación, sin archivar el programa ni alterar el catálogo.
Retomar requiere adaptar a la fecha y situación actuales, no ejecutar la semana
antigua pendiente. La reevaluación puede solicitarse y será necesaria cuando las
entradas no sean utilizables; no implica siempre un test máximo.

**Implementado con STR-027 en desarrollo.** Política de agenda, continuidad y
revisión al retomar: `docs/PROGRAMA_ADAPTATIVO.md`. Javier propone además elegir
solo carrera, solo fuerza/rendimiento o el conjunto dentro de una preparación.
Se recomienda una selección explícita de objetivos entrenados, independiente
del catálogo de pruebas. La confirmación e implementación se registran debajo.

## STR-027 · Selección, cambio y continuidad de un programa · 04/10/2026

Javier confirma implementar el recorrido completo con Clean Architecture.
Cada preparación conserva su elección: preparación completa, solo carrera o
fuerza y otras pruebas. Se muestran y exigen únicamente los datos del alcance
elegido; las pruebas y baremos del catálogo se conservan. Ambos motores siguen
aportando propuestas al mismo coordinador, también cuando participa uno solo.

El servidor permite un solo generador por usuario. Activar o retomar requiere
aceptar una propuesta actual que indique qué otra preparación se pausará.
El cambio es atómico, conserva resultados, cancela únicamente sesiones
automáticas sin empezar y rechaza una ejecución en curso. Cambiar la selección
queda pendiente de aceptación; guardar ese borrador no cambia la pauta activa.
Retomar utiliza el calendario actual y comprueba vigencia/contexto; el historial
compatible de carrera de otras preparaciones aporta carga, no sustituye su marca.
La continuidad posterior conserva el alcance y sigue siendo automática.

Migración `20261004012000` aplicada solo en desarrollo. Contratos, comprobaciones
y límites deportivos: `docs/PROGRAMA_ADAPTATIVO.md`. No cierra la política
pendiente de controles específicos ni la priorización por metas de fuerza.

## STR-028 · Mi semana muestra el programa en curso · 04/10/2026

Javier confirma que «Mi semana» debe mostrar únicamente la tarjeta del programa
en curso, incluyendo el estado que requiere revisar datos. Los borradores,
preparaciones pausadas y terminadas se consultan desde «Mi plan»; no compiten
por espacio ni invitan a iniciar otro programa en la agenda. Si no hay programa
en curso, la agenda explica cómo activar o retomar una preparación.
El filtro de tarjetas conserva el historial y los entrenamientos extra.
Implementación y comprobaciones: `docs/PROGRAMA_ADAPTATIVO.md`.

## STR-029 · Completar estrategias por objetivo sobre el coordinador común · 05/10/2026

Javier aprueba avanzar con selección deportiva por objetivo, ejercicios
específicos/regresiones/apoyos, calibración guiada cuando falten datos, evolución
por bloques, adaptación de la estrategia y alternativas de dosis para el
coordinador. Se conservan estrategias de servidor, coordinación común y gestor
del ciclo; no se crea otro planificador deportivo en Flutter ni se duplican
reglas por ejercicio u oposición. Primera ampliación: flexiones, plancha y
agilidad, con regresiones de carrera y posterior extensión por el mismo contrato.

**Primer tramo implementado en desarrollo el 06/10/2026 (STR-032).** La v3
selecciona principal/apoyo calibrado y fases por respuesta; no activa todo
el banco ni cierra controles máximos o prioridades por déficit. El detalle y las condiciones de cierre están en
`docs/PROGRAMA_ADAPTATIVO.md`. Los 1/2/3/4/6/12 meses son horizontes de
preparación comprobados, no mesociclos obligatorios. La duración exacta de
bloques, controles y reducciones sigue requiriendo reglas por objetivo y
respuesta; no se aprueba una cadencia fija por esta conversación.

## STR-030 · Revisar la experiencia práctica de los bloques · 06/10/2026

Javier aclara que su preocupación por regresiones no descarta STR-029. Mantiene
la dirección de fases deportivas con sesiones adaptativas y pide comprenderla
mediante pantallas navegables, evolución ilustrativa y responsabilidades antes
de incorporar las reglas nuevas. La variedad debe tener finalidad deportiva y
permitir sesiones agradables sin perder especificidad ni comparabilidad.

La maqueta es una propuesta de experiencia, no una implementación del selector
ni aprobación de dosis o duraciones. El detalle está en
`docs/PROGRAMA_ADAPTATIVO.md`. Se conserva STR-029 como siguiente bloque.

## STR-031 · Omitir calentamiento sin alterar la progresión · 06/10/2026

Javier establece que el calentamiento guiado pueda omitirse y aclara que
completarlo tampoco debe modificar por sí solo la progresión. Esta elección no
penaliza la ejecución del trabajo principal ni cambia las rutinas
posteriores. Se registra separada de las series de entrenamiento y no se
convierte en calentamiento completado ni habilita aumentos de carga.
Los resultados e incidencias reales conservan su efecto en la adaptación.
**Implementado y comprobado en desarrollo, 06/10/2026.** El guiado de rendimiento
contiene pasos concretos con temporizador; omitirlos pasa al trabajo principal.
Una comparación con ejecuciones reales acredita igualdad de fase, dosis y
progresión posterior con guiado completado/omitido. Detalle del ejecutor en
`docs/PROGRAMA_ADAPTATIVO.md`.

## STR-032 · Estrategias, fases y calibración v3 · 06/10/2026

Javier autoriza implementar STR-029 y las pantallas propuestas, conservando
carrera. La v3 añade selección por objetivo, referencias independientes por
medición, principal/apoyo calibrado, alternativas sin accesorios, fase real y
previsión, comprobación submáxima que sustituye trabajo y guiado de rendimiento
omisible. No crea un motor en Flutter ni borra pautas/resultados anteriores.
`running_plan_v5` y su adaptador no se redefinen. Migración `20261006000000`
aplicada solo a desarrollo. Parámetros y alcance verificable en
`docs/ESTRATEGIAS_RENDIMIENTO_V3.md`; controles máximos y prioridades por déficit
siguen separados y pendientes. Los plazos operativos no se presentan como
mesociclos científicamente óptimos.

## STR-033 · Un único contexto de disponibilidad y material · 06/10/2026

Se corrige la duplicidad observada por Javier: Perfil y «Mi programa» editan el
mismo `performance_training_contexts`, que ya consume el coordinador. Días
concretos y minutos totales; material exacto del catálogo con selección y
retirada; confirmación de actualidad y limitaciones. Las preferencias antiguas
se conservan como ayuda inicial, sin inventar días ni interpretar «gimnasio»
como disponibilidad de cada aparato. Guardar contexto no reinicia el programa
ni borra resultados: entra en la siguiente adaptación. El cuestionario de
carrera integrado reutiliza la disponibilidad común y mantiene sus datos
deportivos propios. RPC de lectura `get_training_context_settings`, migración
`20261006001000`, aplicada solo en desarrollo. Detalle:
`docs/PROGRAMA_ADAPTATIVO.md`.

## UI-007 · Consultar con barra; configurar y entrenar en pantalla dedicada · 06/10/2026

Javier confirma conservar la posición de cada sección de consulta. Volver a
pulsar su destino activo abre la raíz. Configurar el programa/contexto,
registrar una marca, crear ejercicios, editar sesiones y ejecutarlas se abren
en el navegador raíz, sin barra inferior ni rail. Los formularios avisan solo
ante cambios sin guardar; los editores guardan borradores recuperables, con
aviso si los cambios incompletos no pueden guardarse. Salir del ejecutor
conserva series confirmadas y permite retomar; no equivale a abandonar.
La salida se comprueba en `GoRoute.onExit`, también para cambios de ruta.
Detalle, alcance y límites: `docs/VISUAL_DESIGN.md`.

## DEV-002 · Guardar y subir cada bloque validado · 06/10/2026

Javier confirma que la app de su PC es el estado funcional más actualizado y
pide conservarlo al consolidar Git. Después autoriza expresamente «Sí, guardar
y subir cada bloque validado». Al cerrar un bloque se revisan cambios y archivos
nuevos, se ejecuta la verificación correspondiente y se hace commit y push.
Si algo falla, se conserva el trabajo y se explica el pendiente. No se reduce
la verificación por el plan contratado ni se importan versiones de otros chats
sin contrastarlas con el código local. Procedimiento en `AGENTS.md`.

## UI-008 · Refresh de recorridos, sin cambiar el motor · 06/10/2026

Javier acepta la revisión general y autoriza su implementación por tramos
verificados. La identidad visual se mantiene. Se priorizan navegación previsible,
conservación del trabajo y un siguiente paso claro, incluyendo el panel admin.
`go_router` gestiona todas las pantallas; los diálogos mantienen su naturaleza
modal. Clean Architecture no obliga a convertir widgets con campos, pestañas o
animaciones en StatelessWidget: el estado temporal de presentación es legítimo.
No se introducen reglas de entrenamiento ni consultas directas a Supabase en los
nuevos widgets. El algoritmo se gestiona en otro chat y queda fuera de este
refresh, al igual que cambios o despliegues en producción.

Alcance implementado, verificaciones y pendientes en `docs/VISUAL_DESIGN.md`.

### Ratificación de UI-008 · 07/10/2026

Javier aprueba continuar el refresh de recorridos propuesto a partir del mapa
actual: fiabilidad/retorno/refresco primero, luego Inicio/Mi plan, lenguaje,
Evolución, Biblioteca, admin y cuenta. Los motores se pulirán en sus tareas
propias. El informe pegado se reconcilia con lo ya implementado, sin rehacerlo
ni sustituir el código actual por versiones anteriores. Estado y cierres en
`docs/REFRESH_STATUS_2026_10_07.md` y `docs/VISUAL_DESIGN.md`.

Quedan comprobados el refresco al regresar y el guardado editorial retenido.
Javier reafirma `go_router` para pantallas y `Navigator` para modales; se unifican
los retornos restantes del editor/carrera. Javier pide continuar y se cierra
Inicio/Mi plan con programa en curso, semana y pendientes, manteniendo calendario,
preparaciones y Biblioteca. El resumen distingue guardar una preparación de
iniciar su programa y no traslada reglas deportivas a Flutter. Alcance, pruebas
e imágenes actuales en `docs/REFRESH_PLAN_2026_10_07.md`. El siguiente tramo UX
es Evolución/Marcas, filtros e historial antiguo.

UI-011 cierra después resultados e historial consultable, conservando el límite
UI-010 y las comparativas nuevas como pendiente. El siguiente bloque UX es
Biblioteca: vídeo y gestión de ejercicios propios. Detalle e imágenes del código
actual en `docs/REFRESH_EVOLUTION_2026_10_07.md`.

## TRN-035 · Registro web y recuperación con alta profesional manual · 27/10/2026

Javier aplaza los cobros y pide que el preparador cree y recupere su cuenta desde
Trainer, sin APK, y que ADMIN conceda su acceso. La cuenta sigue siendo la misma
que en el deportista; registrarse no concede Pro, plazas ni permisos. Se añade
un estado propio pendiente antes del MFA del panel; el correo se confirma por
Supabase y la recuperación conserva MFA e identidad. No se elige una pasarela.
[Contrato, configuración y evidencia](TRAINER_WEB_ACCOUNT_2026_10_27.md).

## COST-005 · Umbral de rentabilidad, autónomo y alternativas al anual · 27/10/2026

Javier pide entender cuándo queda dinero tras gastos y añadir la futura cuota
de autónomo. Confirma importes privados de IA actual y posible escenario
posterior, que se usan solo en la hoja local entregada y no se publican aquí.
La nueva primera vista muestra resultado antes de IRPF, equilibrio y objetivo
de ingreso, separando provisiones, trabajo propio, reserva y desembolsos.
La cuota reducida depende de requisitos y no se atribuye automáticamente.
Se recomienda estudiar 39,99 EUR/año manteniendo 3,99 EUR/mes y se compara 34,99;
es una propuesta sin aprobar: COM-004 y el catálogo siguen en 29,99 anual.
No se contratan servicios, no se cambian precios ni se interpreta un umbral de
ventas como autorización para cobrar sin las altas que correspondan.
[Método, alternativas y límites](COST_CONTROL.md#punto-de-equilibrio-y-revisión-del-anual--cost-005--27102026).

## COST-004 · Dinero desembolsado e ingresos Pro en el presupuesto · 27/10/2026

Javier aclara que mantenimiento/soporte los hace él y pide ver qué sale de su
bolsillo, sin confundirlo con trabajo valorado ni concluir pérdidas de caja.
Recuerda los ingresos Pro de 3,99 EUR/mes y 29,99 EUR/año. La hoja separa gastos
externos estimados, reserva sin gastar y valoración opcional del trabajo propio;
no se presenta ningún pago de 375 EUR a un proveedor ni al asistente. Añade Pro
con impuestos/comisiones hipotéticos, ventas anuales en su período y equivalente
mensual separado, sin duplicar usuarios ni convertir vínculos en ventas Pro.
Los ejemplos de pago no son clientes reales ni conversiones garantizadas.
Se contrasta Harbiz distinguiendo mensual/anual e IVA; no se aprueban precios,
contrataciones ni cambios de producto. El total real sigue necesitando facturas.
[Corrección y cálculos](COST_CONTROL.md#caja-ingresos-pro-y-comparación-comercial--cost-004--27102026).

## COST-003 · Escenarios de mantenimiento y un mes de IA de vídeo · 27/10/2026

Javier pide presupuestar el mantenimiento completo de EntrenaOP, su crecimiento
con preparadores/alumnos y al menos un mes de IA generativa para producir vídeos,
para estudiar cuánto cobrar. Se entregan escenarios calculados y hoja editable,
separando tarifas públicas, provisiones, consumo, comisiones por canal, trabajo
de soporte/mantenimiento y gastos todavía sin importe. Se reserva como hipótesis
100 EUR para un mes de vídeo, sin contratar ni renovar automáticamente. Los
precios profesionales propuestos son materia de estudio, no tarifas aprobadas.
No se cambian planes, pagos, cuotas comerciales ni producción. Facturas y datos
privados permanecen fuera del repositorio público.
[Supuestos, resultados y límites](COST_CONTROL.md#escenarios-de-mantenimiento-y-producción-de-vídeos--cost-003--27102026).

## COST-002 · Presupuesto conjunto antes de elegir cobros web · 27/10/2026

Javier plantea el registro y la contratación autónoma del entrenador en web,
después de tener que crear una cuenta desde su móvil. Al proponer Stripe en
pruebas, pide explicar el proveedor y calcular el conjunto de gastos. Stripe no
queda elegido. Se registra inventario, tarifas públicas y modelo de costes;
registro/recuperación web se concretan después en TRN-035 usando Supabase sin
una pasarela. Crear cuenta no concede derechos profesionales. Precios, total
real de explotación y procesador de cobros necesitan concretarse con las
facturas y el consumo, sin contratar ni activar servicios en esta revisión.
[Presupuesto y límites](COST_CONTROL.md#presupuesto-transversal-y-contratación-web--revisión-del-27102026).

## Regla para nuevas decisiones

Una entrada debe ser concreta y comprobable. Si todavía faltan datos, se
registra la pregunta como pendiente en lugar de completar huecos con una
suposición. Los detalles, fórmulas, fuentes y límites pertenecen al documento de
dominio enlazado; este índice debe seguir siendo breve.

## IOS-003 · Instalación en iPhone y límite de HAPT-001 · 10/10/2026

Javier pide instalar en su iPhone la versión incorporada desde Windows.
Se configura su equipo personal de Apple y se instala en Release con
Supabase de desarrollo, manteniendo el esquema compartido de desarrollo
en Debug. La instalación y ejecución física no cierran la validación de
los avisos: Javier comunica ausencia de vibración en el iPhone 12.
Se conserva como incidencia pendiente de diagnóstico; la confirmación
física de Samsung en HAPT-001 no acredita iOS. Los «colapsos» anunciados
requieren todavía descripción o logs. No se modifican producción, datos,
permisos ni patrones para justificar una causa aún desconocida.

Configuración y comprobaciones: `docs/IOS_DEVELOPMENT.md`. Incidencia y
límites de avisos: `docs/WORKOUT_AUDIO_2026_10_08.md`.

## HAPT-002 · Avisos iOS mediante Core Haptics · 10/10/2026

Javier pide resolver ahora la ausencia de vibración en el iPhone. Los avisos
y su prueba manual iOS sustituyen los efectos de interfaz de Flutter por
patrones finitos de Core Haptics, a través del canal nativo ya existente.
Se mantienen las duraciones acordadas en Android, la separación del sonido,
el funcionamiento solo en primer plano y la ausencia de repetición al volver.
No se añaden paquetes, permisos de notificación iOS ni cambios en Android,
web, datos o producción. Una falta de motor o un error se comunica como
fallo, sin acreditar percepción física por la mera aceptación de la API.

Implementación y verificaciones automáticas completas. Javier confirma los
dos pulsos de la prueba manual en su iPhone 12, tras instalar la versión
corregida con Supabase de desarrollo, y confirma después la sincronía
percibida entre vibración y sonido en su prueba. Contrato y comprobaciones
en `docs/WORKOUT_AUDIO_2026_10_08.md`.

## INT-023 · Actualización conjunta de retorno Apple · 31/10/2026

Javier pide terminar el retorno por intervalos y el cierre semanal en una sola
actualización para iPhone, evitando instalaciones sucesivas mientras el Mac de
Isabel está ocupado. Se implementa la lectura de mediciones por actividad de
HealthKit y esfuerzo registrado cuando existen, sin repartir totales ni inventar
mediciones ausentes. La referencia exacta conserva la pauta y el ámbito de cuenta.
La revisión y confirmación reutilizan el puerto y el ciclo de ejecución comunes
a Garmin: semana, historial y preparador vigente comparten el resultado. Pruebas
ficticias y conflictos no pueden completar la cita; la confirmación es idempotente.
El cierre requiere revisar los intervalos y el esfuerzo global; la recogida al
abrir/reanudar es automática con consentimiento. No se promete ejecución con la
app cerrada ni programación automática Apple desde nube. Solo Dev; nueva lectura
y cierre real en el reloj pendientes de aceptación física.
[Contrato y comprobaciones](DEVICE_APPLE_WATCH.md#intervalos-y-cierre-de-la-cita--31102026).

## INT-023 · Criterio del ensayo de retorno real · 01/11/2026

Javier aclara que quiere verificar la recuperación y consulta en Trainer de las
actividades Garmin y Apple Watch. No necesita completar la cita de estas pruebas.
Registrar la misma carrera con dos relojes sirve para este ensayo, sin añadir un
requisito de producto de uso simultáneo. Se acredita retorno real Apple y consulta
en Trainer/Para mí; el archivo nuevo Garmin sigue en revisión por validación.

Plantea admitir la realización posterior de una sesión pendiente, conservando
fecha prevista y real, con límite por concretar. Siete días es recomendación del
agente, no un plazo confirmado ni implementado. Cancelación o sustitución explícita
se diferencia de una sesión pendiente de otro día. No se restaura ni completa la
pauta de prueba como parte de comprobar recepción.
[Prueba, límites y siguiente recorrido](DEVICE_APPLE_WATCH.md#recepción-real-y-consulta-en-trainer--01112026).


## INT-023 · Retorno Garmin recuperado y consulta privada · 01/11/2026

El archivo original reproduce un rechazo por desfase acotado entre fronteras
FIT. La corrección conserva las mediciones, admite hasta dos segundos y exige
orden de inicios, además de los límites existentes. Reenvío oficial posterior
acredita recepción completa en Dev. El ensayo no restaura ni completa su pauta
archivada. Para satisfacer la consulta de Javier se añade a continuación una
bandeja privada de actividades recibidas en «Para mí»; no autoriza lectura de
actividades no asociadas de otros alumnos ni asociación automática por fecha.
El detalle y la validación están en [retorno Garmin](DEVICE_GARMIN_ACTIVITY_RETURN.md#desfase-de-fronteras-fit-y-reenvío-real--01112026).


**INT-023 · 01/11/2026 · bandeja propia implementada:** consulta de actividades
Garmin recibidas sin asociarlas ni completar la pauta archivada, en Trainer/Para
mí. Puerto, resumen y tarjeta compartidos; lectura autenticada restringida al
titular, últimas 30 revisiones actuales y sin resultados ya confirmados. No da
al entrenador acceso a actividad privada no asociada de alumnos. Conserva la
compatibilidad Apple y descarta respuestas tras cambio de cuenta. Migración,
contrato SQL transaccional, análisis y baterías de las tres apps comprobados;
Trainer y ADMIN Dev publican `a1997319`, con revisión, entorno y destino
comprobados por HTTPS; sus CI y la de Garmin/iOS son correctas. Se abre la carrera
real en la bandeja publicada de «Para mí» y se contrastan tiempo, distancia, pulso
y ocho vueltas sin cerrar la pauta archivada. Esta aceptación propia no acredita
consulta por otro preparador ni asociación automática. [Evidencia y límites](DEVICE_GARMIN_ACTIVITY_RETURN.md#bandeja-privada-de-recepción-en-trainer--01112026).


## INT-023 · Retorno autónomo y RPE pendiente · 01/11/2026

Javier pide terminar la recogida y presentación automática al preparador y
confirma expresamente cerrar una sesión acreditada aunque falte RPE, conservando
null y permitiendo añadirlo después. La identificación de la pauta y sus pasos
debe apoyarse en referencias fiables; la ambigüedad, las pruebas, los conflictos
y las pautas archivadas/canceladas conservan revisión, sin cierres inventados.
Se implementa primero el aviso HealthKit hacia el sincronizador autenticado,
sin credenciales ni recetas duplicadas en el adaptador nativo. En Dev ya se
implementan y validan el cierre acreditado sin RPE, su incorporación posterior y
la asociación automática protegida. La aceptación física del segundo plano
sigue pendiente de actualizar y probar la instalación iOS.
[Contrato de recogida](DEVICE_APPLE_WATCH.md#recogida-por-avisos-de-salud--01112026).

Javier también confirma el objetivo de que Isabel pueda autorizar a ambos
preparadores a consultar resultados deportivos. Es un permiso separado del
calendario, apagado por defecto y revocable; no incluye conversaciones, notas,
medios privados ni acceso a su historial general de Salud. La ampliación está
implementada en Dev, sin activar el permiso en cuentas reales. Requiere calendario
compartido y se retira también al apagarlo o finalizar el último vínculo externo.
Cada consulta exige servicio y vínculo vigentes, MFA y sesión activa. El autor
conserva su acceso habitual; el permiso abre resultados completados del calendario
a los demás preparadores activos, incluidos los que el alumno acepte después.
[Contrato y validación](TRAINER_MULTI_COACH_2026_10_24.md).

Javier confirma también un margen de hasta siete días después de la fecha
prevista para asociar/cerrar una pauta realizada otro día. Se utiliza la fecha
real de realización, no la llegada de la sincronización, y se conserva revisión
ante candidatos dudosos. El margen ya se aplica al cierre automático y a la
confirmación manual; fuera de él se conserva la actividad sin completar la pauta. Apple
exige la referencia WorkoutKit y todas las fases medidas; Garmin contrasta el
contenido exportable del FIT con las versiones enviadas. Referencias insuficientes
o versiones retiradas conservan revisión. El desempate entre citas iguales se
actualiza el 19/11 según el criterio descrito a continuación.

## Pautas realizadas un día antes · 19/11/2026

Javier confirma haber realizado hoy la carrera pautada para mañana. Se admite
un día de adelanto, manteniendo los siete días posteriores y conservando por
separado la fecha prevista y la realización real. El margen se aplica al cierre
automático y a la asociación manual de Garmin y Apple.

La búsqueda Garmin incluye las versiones actuales y retiradas del día siguiente:
excluirlas podía hacer parecer inequívoca una receta igual pendiente de días
anteriores. Javier corrige el criterio inicial que dejaba siempre en revisión
dos citas iguales: tras identificar el contenido exacto del FIT, se elige la
cita con fecha prevista más cercana al día local de realización, no al de
recepción. Se mantiene el margen de un día antes a siete después. Un empate
entre citas, una versión retirada ganadora o un conflicto al cerrar exigen
revisión; no se intenta otra pauta más lejana. Las versiones de una misma cita
se agrupan y su versión vigente aporta la fecha del desempate. Una receta solo
retirada sigue participando como conflicto. El nombre no acredita la receta.
La corrección de una asociación ya confirmada exige comprobar el destino
indicado por el titular, la equivalencia de recetas y la ausencia de cambios
posteriores; conserva la
misma ejecución y deja constancia de la asociación anterior.
[Contrato y comprobación](DEVICE_GARMIN_ACTIVITY_RETURN.md#pauta-adelantada-y-recetas-iguales--19112026).

## Vídeos de ejercicios en vertical · 07/11/2026

Javier confirma 9:16 como formato preferido para las nuevas demostraciones y
las zancadas como primer piloto en móvil. La ficha conserva la proporción de
la portada y el reproductor respeta la del clip, incluido el catálogo
horizontal. La preferencia no es una restricción de subida. El contraste con
el MP4 definitivo de zancadas queda pendiente.
[Comportamiento del reproductor](VIDEOS.md#formato-vertical-para-nuevas-demostraciones--07112026).

## Nombres visibles de los saltos · 24/11/2026

Javier aprueba nombres en español para CMJ, squat jump, drop jump y pogo jumps
en la biblioteca de Dev. Las últimas tres fichas incluyen el nombre inglés al
final de la descripción. En la primera, la sigla CMJ acompaña al nombre español.
[Nombres de las fichas](CATALOGO_FUERZA_RENDIMIENTO_V1.md#nombres-visibles-de-los-saltos--24112026).

## Primera tanda de ejercicios para mejorar dominadas · 24/11/2026

Javier aprueba las ocho fichas iniciales para preparar programas guiados. El
aguante prono se pauta por duración y las otras siete por repeticiones. Las
fichas están en Dev para la autoría manual de sesiones.
[Ejercicios y medición](CATALOGO_FUERZA_RENDIMIENTO_V1.md#ejercicios-para-la-progresión-de-dominadas--24112026).
