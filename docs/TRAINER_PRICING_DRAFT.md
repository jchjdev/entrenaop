# Precios y cupos profesionales · ensayo v3 del 02/11/2026

## Tarifas aprobadas para el catálogo de pruebas v4 · 23/12/2026

Javier aprueba conservar los importes de Básico y Profesional de v3 y elevar
el suplemento de Completo conforme a los siguientes importes mensuales:

| Plazas | Básico | Profesional | Completo |
| ---: | ---: | ---: | ---: |
| 5 | 12,90 | 19,90 | 24,90 |
| 10 | 17,90 | 25,90 | 35,90 |
| 20 | 25,90 | 35,90 | 53,40 |
| 50 | 40,90 | 53,90 | 93,90 |
| 100 | 55,90 | 73,90 | 138,90 |

El suplemento de Completo sobre Profesional cuesta un euro por cada una de
las primeras diez plazas, 0,75 EUR por las siguientes cuarenta y 0,50 EUR
por cada plaza hasta cien. Se conserva el selector unitario, el directorio
opcional de Básico (4,90 EUR/mes) y los precios históricos de los contratos.
El tratamiento fiscal y el estudio de más de cien plazas siguen pendientes.
La aprobación autoriza configurar y comprobar el catálogo en Stripe Sandbox
y Dev antes de abrir ventas reales. [Exportación v4](commercial/trainer_pricing_sandbox_v4.json).

## Revisión comercial · 21/12/2026

Javier confirma mantener Básico, Profesional y Completo para el lanzamiento,
terminar sus prestaciones y ensayar el circuito completo antes de habilitar los
cobros. Pide revisar las tarifas. Los importes de v3 siguen siendo de prueba.

**Estrategia posterior confirmada:** Javier prefiere una entrada asequible que
facilite captar entrenadores, teniendo en cuenta las diferencias de prestaciones
frente a plataformas consolidadas. Propone estudiar una tarifa plana para
carteras grandes. Como referencia, TrainerStudio publica una tarifa de 149 EUR
mensuales antes de IVA para alumnos ilimitados en España.
[Tarifas oficiales](https://www.trainerstudio.es/es/llm-info).

Se estudiará a partir de 100 alumnos un plan para grandes carteras, con posible
cuota máxima de Básico y Profesional cuando el uso real lo permita. En Completo
el Pro autónomo incluido por alumno hace necesario revisar por separado su
coste y los derechos que concedería una contratación ilimitada. Los límites de
medios, seguridad y uso técnico siguen siendo independientes. No se ha aprobado
el umbral, importe ni modalidad comercial de este plan futuro.

### Comparación de tarifas mensuales

Referencias públicas consultadas el 21/12/2026, en EUR y antes de IVA para las
ofertas comparadas de terceros. Las prestaciones, en particular nutrición,
marca propia, automatización y soporte, difieren entre productos.

| Producto | 5 clientes | 50 clientes | 100 clientes |
| --- | ---: | ---: | ---: |
| EntrenaOP Básico v3 | 12,90 | 40,90 | 55,90 |
| EntrenaOP Profesional v3 | 19,90 | 53,90 | 73,90 |
| EntrenaOP Completo v3 | 24,90 | 67,90 | 92,90 |
| Harbiz (Basic 5 / Pro 50) | 19,00 | 119,00 | Consulta del selector |
| TrainerStudio | 19,00 | 99,00 | 149,00 (ilimitado) |

Fuentes: [Harbiz](https://www.harbiz.io/tarifas),
[TrainerStudio, importes de España](https://www.trainerstudio.es/es/llm-info).
TrainerStudio ofrece tres alumnos gratis y [Trainerize](https://www.trainerize.com/pricing/)
uno gratis; conviene considerar la facilidad de probar Trainer al lanzar.

### Ajuste propuesto para Completo

La diferencia Profesional–Completo de v3 cae de 1 EUR por plaza en cinco
alumnos a 0,19 EUR en cien, pese a incluir Pro autónomo para cada alumno
elegible. Una suscripción individual anual equivale aproximadamente a 3,33
EUR/mes, aunque no todos los alumnos la comprarían por separado. El suplemento
es el punto más débil de la curva comercial: a 100 alumnos los 19 EUR extra
aportan muy poco margen para uso, soporte y sustitución de compras individuales.

Propuesta para estudiar: conservar Básico y Profesional de v3 y sustituir solo
el suplemento de Completo por tramos marginales de 1 EUR por las primeras 10
plazas, 0,75 EUR por las siguientes 40 y 0,50 EUR por cada plaza adicional.

| Plazas | Básico | Profesional | Completo v3 | Completo propuesto |
| --- | ---: | ---: | ---: | ---: |
| 5 | 12,90 | 19,90 | 24,90 | 24,90 |
| 10 | 17,90 | 25,90 | 31,90 | 35,90 |
| 20 | 25,90 | 35,90 | 43,90 | 53,40 |
| 50 | 40,90 | 53,90 | 67,90 | 93,90 |
| 100 | 55,90 | 73,90 | 92,90 | 138,90 |

La propuesta mantiene la entrada de Completo y el descuento gradual, con un
suplemento medio de 0,65 EUR/plaza a 100. Conserva el precio único por capacidad
contratada. No se ha aprobado ni trasladado al catálogo de Stripe.

### Comisiones e impuestos: sensibilidad

Stripe publica 1,5 % + 0,25 EUR para tarjetas estándar EEE y 0,7 % por volumen
de Billing. Si los importes de v3 fueran PVP con un IVA hipotético del 21 %,
Completo/100 dejaría 74,48 EUR/mes tras ese impuesto y las comisiones indicadas,
antes de infraestructura, soporte e impuestos sobre resultados. La diferencia
con Profesional sería 15,28 EUR (0,15 EUR por plaza). La propuesta de 138,90
EUR, con la misma hipótesis, dejaría aproximadamente 111,49 EUR. Son escenarios
de cálculo, pendientes de concretar el tratamiento fiscal y el coste real.
[Stripe Payments y Billing](https://stripe.com/es/pricing).

Antes de decidir precios finales, medir alumnos activos, consumo de medios y
coste de soporte con el piloto, validar la regla de cupo de los tres planes y completar
el asistente de planificación profesional. Ver
[control de costes](COST_CONTROL.md).

### Revisión conjunta de Básico, Profesional y Completo · 21/12/2026

Javier pide revisar las tres curvas antes de preparar precios nuevos en Stripe.
Se amplía la comparación a Everfit, que publica 19/29/49/95/140 USD mensuales
para 5/10/20/50/100 clientes en Pro y permite empezar con hasta cinco clientes
en su modalidad gratuita. Hevy Coach parte de 25 USD mensuales para diez
clientes, incluye Hevy Pro para los alumnos, y exige retirar clientes para bajar
de cupo. Son referencias en USD; no se equiparan directamente a euros.
[Everfit](https://everfit.io/pricing/), [Hevy Coach](https://hevycoach.com/pricing/),
[Hevy Coach, cambio de plan](https://hevycoach.com/).

Propuesta conjunta de lanzamiento, pendiente de aprobación comercial:

| Alumnos | Básico v3 | Básico propuesto | Profesional v3 | Profesional propuesto | Completo v3 | Completo propuesto |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 5 | 12,90 | 12,90 | 19,90 | 19,90 | 24,90 | 24,90 |
| 10 | 17,90 | 17,90 | 25,90 | 26,90 | 31,90 | 35,90 |
| 20 | 25,90 | 26,90 | 35,90 | 38,40 | 43,90 | 54,90 |
| 35 | 34,90 | 37,40 | 46,40 | 51,15 | 57,40 | 78,90 |
| 50 | 40,90 | 44,90 | 53,90 | 60,90 | 67,90 | 99,90 |
| 75 | 49,65 | 56,15 | 65,15 | 74,65 | 81,65 | 126,15 |
| 100 | 55,90 | 64,90 | 73,90 | 85,90 | 92,90 | 149,90 |

Se recomienda mantener las tres cuotas de entrada para facilitar el acceso a
preparadores pequeños. Básico sigue muy por debajo de las referencias españolas
de 50 y 100 clientes, con incremento limitado para las carteras grandes.
Profesional conserva un incentivo frente a Básico con directorio: a cinco
plazas, 19,90 frente a 17,80 EUR, con Pro personal y asistencia profesional en
la oferta objetivo. A cien plazas el diferencial crece para cubrir más uso del
asistente. Completo añade al Profesional un suplemento explícito por plaza,
con descuento por volumen y sin caer al diferencial medio de 0,19 EUR de v3.
En esta curva el suplemento medio a cien plazas es 0,64 EUR.

La tabla conserva el selector unitario y el complemento de directorio de
4,90 EUR/mes en Básico. Tramos marginales propuestos para poder comprobar cada
capacidad de cinco a cien sin saltos de tarifa:

| Tramo | Básico | Profesional | Suplemento Completo sobre Profesional |
| --- | ---: | ---: | ---: |
| Primeras 5 (cuota total) | 12,90 | 19,90 | 5,00 |
| 6–10 | 1,00 | 1,40 | 0,80 |
| 11–20 | 0,90 | 1,15 | 0,75 |
| 21–35 | 0,70 | 0,85 | 0,75 |
| 36–50 | 0,50 | 0,65 | 0,75 |
| 51–75 | 0,45 | 0,55 | 0,50 |
| 76–100 | 0,35 | 0,45 | 0,50 |

Con la hipótesis anterior de IVA y comisiones estándar Stripe, quedan antes de
otros costes 35,87/48,74/80,11 EUR mensuales para Básico/Profesional/Completo de
50 plazas y 51,96/68,85/120,34 EUR para 100. El coste real del asistente, medios,
servidor, soporte y adquisición de usuarios debe contrastarse durante el piloto.
Los importes anteriores siguen configurados hasta acordar el catálogo y su
tratamiento fiscal; esta revisión no cambia suscripciones, Stripe ni la web.

## Catálogo gradual v3 · 02/11/2026 · autorizado solo para pruebas

Javier aprueba llevar la propuesta gradual al sandbox de Stripe y al catálogo
Dev, con cupos elegibles **de uno en uno entre 5 y 100**. No autoriza cobros
reales ni cambiar el precio de contratos ya pagados. Se conservan los totales
propuestos en 5/10/20/50/100 y se introducen fronteras en 35 y 75, puntos medios
entre 20/50 y 50/100. No acredita rentabilidad: antes de vender se contrastarán
medios, soporte, procesamiento, impuestos y uso real.

### Dos decisiones independientes

1. Nivel de servicio: Básico, Profesional o Completo.
2. Plazas contratadas: cualquier entero entre 5 y 100. Más de 100 queda para
   una propuesta específica. Cinco es el mínimo del ensayo, revisable antes de vender.

Solo los alumnos externos activos ocupan plaza. Las plazas contratadas son la
capacidad máxima elegida, no una facturación variable automática por actividad.
Un alta dentro del cupo no añade cargos. Para mí, inactivos, archivados e
invitaciones pendientes quedan excluidos conforme al contrato actual.

### Prestaciones objetivo y estado real

| Prestación | Básico | Profesional | Completo | Estado |
| --- | --- | --- | --- | --- |
| Ejercicios, sesiones y programas propios; biblioteca oficial autorizada | Incluido | Incluido | Incluido | Implementado |
| Agenda, citas, asignación, resultados, técnica, formularios y conversación | Incluido | Incluido | Incluido | Implementado; aceptación de recorridos en curso |
| Para mí, sin ocupar plaza; varios preparadores por alumno con aislamiento | Incluido | Incluido | Incluido | Implementado |
| El alumno recibe, ejecuta y registra lo pautado sin comprar Pro | Incluido | Incluido | Incluido | Contrato implementado |
| Ficha en directorio, voluntaria y sujeta a controles | Extra opcional | Incluido | Incluido | Conectada al plan vigente pagado en Dev; requiere foto, consentimiento y publicación |
| Pro personal del preparador | Compra o concesión aparte | Incluido | Incluido | Implementado en Dev; aceptación Stripe y móvil pendiente |
| Algoritmo como asistente para preparar y adaptar propuestas de alumnos | No incluido | Previsto | Previsto | Herramienta profesional pendiente; exige revisión del preparador |
| Pro autónomo de los alumnos activos vinculados | Compra individual aparte | Compra individual aparte | Incluido | Implementado en Dev; vigencia por cobertura y vínculo, aceptación Stripe y móvil pendiente |

El entrenador conserva en todos los niveles la decisión de qué asignar. El
asistente propuesto debe reutilizar el motor deportivo y su versionado, y
permitir revisar o descartar antes de publicar. No es asesoramiento generativo
ni autoriza a sustituir automáticamente planes personales u otros preparadores.
Pro autónomo no es necesario para el servicio asignado: el Completo añadiría
las prestaciones personales de Pro que correspondan, con derechos por origen.

No anunciar como disponible una fila pendiente. En Dev la cobertura pagada
activa herramientas, cupo, directorio y Pro según plan; el asistente sigue
pendiente de implementación y aceptación antes del lanzamiento comercial.

Los futuros cobros alumno → preparador se consideran un circuito común de
gestión, con comisiones y condiciones por concretar. No se incluyen en la venta
actual ni se promete procesamiento gratuito o soporte prioritario ilimitado.

### Curva mensual propuesta, en céntimos y por tramos marginales

| Plazas | Básico | Profesional | Completo |
| --- | ---: | ---: | ---: |
| Primeras 5, cuota total | 12,90 | 19,90 | 24,90 |
| Cada adicional de la 6 a la 10 | +1,00 | +1,20 | +1,40 |
| Cada adicional de la 11 a la 20 | +0,80 | +1,00 | +1,20 |
| Cada adicional de la 21 a la 35 | +0,60 | +0,70 | +0,90 |
| Cada adicional de la 36 a la 50 | +0,40 | +0,50 | +0,70 |
| Cada adicional de la 51 a la 75 | +0,35 | +0,45 | +0,55 |
| Cada adicional de la 76 a la 100 | +0,25 | +0,35 | +0,45 |

Se suman los bloques usados, sin recalcular retroactivamente todas las plazas
al precio del último tramo. Así el total siempre aumenta al añadir capacidad,
el coste medio por alumno baja y el salto de frontera no crea cobros bruscos.
El descuento es por volumen dentro del mismo nivel; no se anuncia un ahorro
frente a prestaciones sueltas que no tengan un precio independiente comparable.

La división mantiene los totales de v2: el bloque 21–50 se reparte en dos
mitades de 15 plazas con su media anterior ±0,10 EUR; el bloque 51–100, en dos
mitades de 25 con su media anterior ±0,05 EUR. La primera mitad facilita la
transición y la segunda recompensa mayor volumen. Así se conservan 50/100 y
las seis tarifas marginales descienden en todos los niveles, sin descuentos
arbitrarios sobre el total ni saltos al pasar de 35 a 36 o de 75 a 76.

| Cupo elegido | Básico/mes | Profesional/mes | Completo/mes |
| --- | ---: | ---: | ---: |
| 5 | 12,90 | 19,90 | 24,90 |
| 7 | 14,90 | 22,30 | 27,70 |
| 10 | 17,90 | 25,90 | 31,90 |
| 20 | 25,90 | 35,90 | 43,90 |
| 35 | 34,90 | 46,40 | 57,40 |
| 50 | 40,90 | 53,90 | 67,90 |
| 75 | 49,65 | 65,15 | 81,65 |
| 100 | 55,90 | 73,90 | 92,90 |

Importes en EUR vigentes únicamente en el ensayo; el PVP fiscal definitivo
sigue pendiente. Básico con directorio añade **4,90 EUR/mes** al mismo cupo;
Profesional y Completo lo incluyen en su oferta objetivo. La selección del
extra no publica ninguna ficha automáticamente.
Medios mantienen cuotas técnicas: ni Pro ni mayor cupo prometen vídeos,
almacenamiento, transferencia o generación ilimitados.

### Cómo presentarlo en la web oculta

Una lista de herramientas comunes y tres tarjetas con la diferencia concreta:
«Planifica y acompaña», «Añade asistencia y Pro personal», «Incluye Pro para tus
alumnos». Selector compartido de cupo por unidades, precio total mensual y
coste medio por alumno. Comparativa desplegable, límites de medios y alcance
actual junto a la contratación. Las funciones pendientes deben identificarse
como futuras, sin usar la tarjeta de precio para fingir que ya se entregan.
No mostrar saltos a diez cuando se necesitan seis. La maqueta y el portal deben
conservar etiquetas explícitas de ensayo y de prestaciones futuras.

Fuente de cálculo: `tools/trainer_pricing_catalog.py`, con céntimos enteros.
[Tabla completa exportable para la web oculta](commercial/trainer_pricing_sandbox_v3.json).
Se comprueban las 96 capacidades por cada una de las cuatro variantes comerciales.
Cada oferta tiene precio fijo mensual y cantidad Stripe 1: no se cambia el modelo
de factura ya probado. Cuatro ofertas de cinco conservan su identidad y versión;
las otras 380 son nuevas. Las 16 ofertas antiguas de cupos superiores dejan de
ofrecerse para compras nuevas en Dev, conservando filas y precios Stripe para
pedidos preparados, facturas, renovaciones y auditoría. No se migra un contrato
pagado ni un cambio ya confirmado al catálogo nuevo de forma automática.

La ampliación sin pérdida de prestaciones se confirma tras pagar la diferencia;
las reducciones se programan al renovar. Una transición mixta, por ejemplo
Completo/5 → Profesional/10, sigue aplicándose en conjunto al renovar: separar
el aumento inmediato de la bajada posterior requiere otra decisión comercial.

En los tres planes, por decisión de Javier del 21/12, la contratación y los
cambios requieren un cupo que cubra todos los alumnos activos. Una reducción
confirmada reserva el cupo futuro hasta su aplicación o anulación. El entrenador
finaliza primero los servicios de los alumnos que ya no entrena, conservando el
historial. Un cambio a Profesional o Básico retira Pro de los alumnos cuando
finalice la cobertura de Completo; compras personales y regalos independientes
siguen vigentes. Regla implementada en Dev con `20261221104500` y `20261221105900`.

## Revisión abierta · 02/11/2026

**Histórico:** los precios y cupos de esta revisión quedan sustituidos por v3 arriba. La transición mixta sigue pendiente.

Javier pide revisar importes y cupos, especialmente Completo/100 a 206,90 EUR,
y permitir estudiar cantidades como 5, 6, 7, 8 o 9 alumnos. La tabla siguiente
conserva el catálogo histórico del sandbox; no se adopta como tarifa comercial.
El suplemento fijo de 1 EUR por plaza de Completo es una hipótesis no validada
contra costes, consumo o disposición a pagar.

Propuesta para concretar, todavía sin aprobación de importes ni implementación:

- Elegir un cupo contratado con incrementos unitarios, manteniendo «Para mí» y
  alumnos inactivos fuera del cómputo. No generar cargos sorpresa por cada alta.
- Cuota de entrada con un cupo incluido y precio marginal decreciente por
  volumen. Distinguir descuento gradual de cobrar todas las plazas al precio
  de un tramo nuevo; añadir una plaza no debe abaratar el total contratado.
- Separar herramientas profesionales, extras de Pro/algoritmo/directorio y
  presupuesto técnico de medios. El servicio asignado ya se consume sin Pro;
  Pro incluido sigue siendo una prestación adicional por definir y activar.
- Recalcular el suplemento de Completo con costes medidos y escenarios de uso.
  No prometer vídeo ilimitado ni concluir que una cifra asegura rentabilidad o
  que nadie la pagaría.

La regla publicada aún difiere cualquier cambio mixto con pérdida de nivel.
Así, Completo/5 → Profesional/10 conserva cinco plazas hasta renovar. Propuesta
principal: ampliar ahora en el nivel vigente y programar la bajada al renovar;
por ejemplo, Completo/10 ahora y Profesional/10 al final del periodo. Se debe
mostrar y aceptar la diferencia proporcional de **Completo**, no presentar los
2 EUR entre las cuotas de origen/destino como si fueran ese cargo. Esta revisión
no autoriza implementar ni cobrar esa transición compuesta.

Referencia contrastada el 02/11/2026: la [web pública de Harbiz](https://www.harbiz.io/tarifas)
muestra Basic con 5/15/30/40 clientes y Pro con 50/75/100/200, entre otros cupos.
Esto no acredita la curva por alumno del panel que Javier vio durante la prueba.
No confundir precios mensuales, equivalentes con pago anual e impuestos.

Antes de reemplazar el catálogo de ensayo: acordar curva y suplementos,
contrastar costes/uso y definir la transición mixta. Los precios Stripe vigentes
y las suscripciones ya pagadas permanecen sin cambios.

Estado: **catálogo provisional autorizado solo para pruebas**, sin precios
comerciales definitivos ni cobros reales. Javier autoriza el 31/10 convertir la
tabla en ofertas sandbox para probar registro, pago y habilitación del cupo.
Directorio incluido en Profesional/Completo y extra opcional en Básico conserva
su acuerdo de producto; **su concesión comercial y Pro aún no están conectados**.

## Hipótesis mensual para debatir

**Maqueta web autorizada · 31/10/2026:** Javier pide mostrar estos importes y
prestaciones como provisionales en la presentación local de Trainer. Autoriza
su comparación orientativa, no su conversión en ofertas definitivas. El registro
y la contratación enlazan al portal existente, cuyo catálogo de ensayo conserva
su propio estado. No se activan cobros reales ni un algoritmo profesional, ni
se duplican el registro o el panel. Detalle en [WEBSITE.md](WEBSITE.md).

Importes en EUR usados como propuesta comercial de simulación; no se anuncian
como PVP final ni se fija su tratamiento fiscal. No son un cálculo de coste ni
una garantía de rentabilidad. Cruzar almacenamiento/transferencia y presupuesto
antes de decidir venta, anualidad o descuentos.

| Alumnos activos contratados | Básico | Profesional | Completo |
| --- | ---: | ---: | ---: |
| 5 | 12,90 | 19,90 | 24,90 |
| 10 | 19,90 | 26,90 | 36,90 |
| 20 | 29,90 | 36,90 | 56,90 |
| 50 | 59,90 | 66,90 | 116,90 |
| 100 | 99,90 | 106,90 | 206,90 |

Hipótesis comerciales de la tabla; sus prestaciones siguen pendientes:

- Profesional suma 7 EUR a Básico e incluiría directorio y Pro personal.
- Completo suma a Profesional 1 EUR por **plaza contratada**, no un cargo variable
  calculado por cada alta. Pro se concedería solo a alumnos activos elegibles.
  El suplemento es una hipótesis comercial, no el coste estimado de dar Pro.
- Básico podría añadir directorio por 4,90 EUR/mes. Proponer una contratación y
  renovación conjunta del plan/complemento, evitando dos pagos o renovaciones
  desconectadas. El detalle de ofertas y cambios requiere diseño posterior;
  este borrador no impone una integración Stripe de múltiples líneas.
- No cobrar aún un suplemento por algoritmo profesional: no está implementado.
  Mantenerlo como propuesta futura revisable y distinguirlo del algoritmo
  personal que ya forma parte de la app Pro.
- La tabla no aprueba cobertura Pro comercial, acumulación con tiendas, nuevas
  cuotas de vídeo ni una anualidad. Concretar esos contratos antes de ofrecerlos.

## Reglas ya acordadas y límites

Cupo por alumnos externos activos de cada preparador. «Para mí», inactivos,
archivados e invitaciones pendientes no ocupan plaza. Un alumno con dos
preparadores ocupa una plaza en cada servicio, sin duplicar cuentas. Recibir y
realizar lo pautado no exige Pro del alumno. Concesiones de ADMIN, Pro personal,
vínculo deportivo y fuente pagada siguen separados.

La cancelación conserva el periodo pagado; una reducción no expulsa alumnos ni
borra datos. Falta decidir fechas/prorrateo para cambios, gestión de exceso,
impagos/cortesía, reembolsos, condiciones e impuestos. No se activan políticas
por inferencia de esta tabla. Los límites técnicos de medios permanecen propios;
no se promete almacenamiento o vídeo ilimitado.

Referencia: [contrato comercial](TRAINER_COMMERCIAL_CONTRACT.md),
[directorio y observaciones de uso](TRAINER_PLATFORM.md),
[control de costes](COST_CONTROL.md).

## Catálogo de ensayo conectado · 31/10/2026

Veinte precios mensuales inmutables en el entorno de prueba de EntrenaOP:
cinco cupos por cada nivel y cinco ofertas conjuntas Básico + directorio.
El suplemento de 4,90 EUR se integra en una oferta única, con una renovación.
El servidor conserva importe, moneda, precio Stripe y capacidad; el cliente
solo elige el identificador de oferta. Un pedido pendiente mantiene esa oferta.
El pago acreditado concede acceso profesional y cupo, **no concede todavía Pro
ni publica/habilita comercialmente una ficha de directorio**. La pantalla avisa
del alcance limitado. El ensayo antiguo de 1 EUR sigue disponible para pedidos
anteriores; el selector moderno no lo mezcla con las nuevas tarifas.

Antes de venta real hay que estudiar una curva por alumnos adicionales y su
coste marginal. Los saltos 5/10/20/50/100 sirven para validar cupos, no aprueban
que añadir un alumno obligue a saltar a una tarifa desproporcionada. No se crean
cargos automáticos por alta, ni se asume la curva o los precios de Harbiz.
Impuestos y Stripe Tax quedan por configurar tras concretar la fiscalidad; el
ensayo no aprueba PVP con/sin IVA ni activa cálculo fiscal automático.

Validación: pruebas SQL transaccionales de las veinte ofertas, sin altas ni
pagos persistentes de fixtures; regresiones de identidad, MFA, pago, regalos e
idempotencia. Posteriormente se acredita una compra de Completo/cinco plazas por Checkout,
sin regalo manual: véase el contrato comercial. No se confunde ese caso con
veinte pagos por tarjeta ni con las simulaciones SQL.
