# Sesión, tiempo y ancho de Mi semana · UI-019/020 · 08/10/2026

## Registro en la fila de la serie

En **Series y registros**, los ejercicios de series simples muestran todas
sus filas juntas, con la actual destacada y las siguientes como **Por
realizar**. El bloque de cada ejercicio se puede plegar. El panel abre en la
última serie pendiente de confirmar o en la actual. Los campos se adaptan a
la pauta: repeticiones, tiempo o metros, con carga y esfuerzo cuando procedan.
En una sujeción se puede registrar lastre y el RPE pautado. El RIR corresponde
a las tareas con repeticiones que lo admiten.

Las columnas de la vista compacta alinean el número, el dato y el ✓ a la
misma altura. Las casillas tienen ancho acotado y las rayas de las series
pendientes conservan el centro de su columna. Se centran solo las columnas
visibles, con el mismo espacio para el número y el ✓ en los extremos. Con
texto ampliado se muestran etiquetas junto a los campos.
En iOS, desde `1.34.2+77`, y en Android, desde `1.34.4+79`, las casillas
se muestran como texto hasta que se tocan. Al perder el foco vuelven a
mostrar el dato escrito. El cambio se limita al panel de series y aborda
los recuadros grises observados al abrir el panel y al plegar ejercicios.
En el Samsung A32 se reprodujo el fallo con la beta de Google Play. Una
instalación de prueba separada verificó las casillas, el teclado numérico,
los valores después de plegar el ejercicio y el inicio del descanso.

Desde `1.34.3+78`, en series simples, el resultado válido que se escribe o
mide con el cronómetro queda registrado localmente al terminar la serie.
Escribir o corregir un resultado válido en una serie ya terminada lo guarda
en su fila. Los resultados guardados así se sincronizan al cerrar el entreno
por el mismo recorrido que los registros manuales. Se mantiene el ✓ en la
serie actual para terminarla e iniciar el descanso que corresponda. Editar
otra fila durante el descanso conserva el reloj. Una serie con el cronómetro
activo se termina desde el ejecutor.

Los objetivos rellenados por la app, los datos inválidos y los borradores
antiguos de procedencia desconocida requieren revisión. Carrera, formatos
guiados y protocolos con controles propios conservan sus editores.

## Cierre con registros pendientes

Al acabar con datos pendientes, **Finalizar con registro parcial** aparece
debajo de **Revisar series**. Durante una sesión elegible en curso, desde 1.33.1
**Terminar sin registrar todo** se ofrece en el diálogo **¿Salir de la sesión?**.
El cierre abarca las sesiones de biblioteca, personales, las
pautas normales del entrenador y las sesiones de programas por fases. El cierre
registra el final del entrenamiento y conserva las marcas de tiempo y resultados
confirmados. Las series sin confirmar permanecen pendientes y las omitidas
conservan su estado. En los programas por fases el avance se confirma aparte.

El detalle del historial permite **Completar registros pendientes**. Los
borradores de series y AMRAP quedan vinculados a la cuenta y al intento en el
dispositivo donde se escribieron. Los resultados que se confirmen después se
guardan en el mismo entreno con las validaciones manuales habituales. Si hay una
operación confirmada sin conexión, usa la cola de sincronización de la cuenta.

El servidor comprueba la propiedad y excluye las pautas de preparación o del
algoritmo, incluso al reutilizar una plantilla normal o repetir una pauta. Esas
sesiones conservan los requisitos de su cierre habitual. Cerrar parcialmente un
intento repetido conserva el resultado original de la cita en Mi semana.

## Ajustes del descanso en curso

Los descansos que se pueden saltar muestran **− 10 s** y **+ 10 s** junto al
reloj. Cada toque ajusta la fecha de fin de ese descanso, que comparte la app con
la pantalla bloqueada. **Saltar descanso** está disponible durante toda la
cuenta atrás. Restar hasta cero termina el descanso. Estos botones solo modifican
la pausa en curso. El resto de pausas utiliza la configuración de esa ejecución.

### Descansos antes de empezar

La cabecera «Antes de empezar» ofrece la flecha para volver. El deportista puede
revisar la sesión y ajustar los controles de preparación. El menú «Opciones de
sesión» y sus acciones de finalizar o descartar aparecen tras pulsar «Empezar
entrenamiento» y guardar la preparación.

La preparación agrupa las series por ejercicio y permite consultar la técnica.
En fuerza se puede ajustar el descanso entre series de cada ejercicio y las
pausas al cambiar de ejercicio o bloque. En circuitos y superseries se distingue
la pausa entre ejercicios de la pausa entre rondas. Solo se ofrecen transiciones
que existen en la sesión. Cada transición aplica una sola pausa. Se admiten
00:00 a 60:00 y se pueden recuperar los tiempos originales de cada grupo.
Los cambios se conservan por cuenta y ejecución en el móvil al pulsar Empezar,
incluso sin conexión. La plantilla y las prescripciones históricas se conservan.
Los protocolos de reloj, carrera y pruebas mantienen sus tiempos pautados.

## Repetir una sesión pautada

**Mi semana** ofrece **Repetir entrenamiento** debajo de **Ver resultado** al
cerrar una pauta por finalización o abandono. El servidor comprueba propiedad,
acceso vigente del preparador y Pro cuando se trata de una pauta adaptativa.
Crea una ejecución con las series prescritas del resultado guardado y datos
reales vacíos. Si ya hay una repetición abierta, la tarjeta ofrece
**Continuar repetición**. Otro entrenamiento en curso conserva la advertencia
de sesión abierta habitual.

Desde `1.33.2+74`, el detalle del resultado ofrece la misma acción fija en la
parte inferior, con el acabado de «Empezar sesión» en la vista previa. Permanece
visible al desplazarse y reserva espacio para consultar el final del resultado,
respetando el área del gesto del sistema y el texto ampliado. Está disponible
tanto si se llega desde **Inicio → Ver resultado** como desde **Mi semana**
o el historial. Solo aparece en el resultado que sigue enlazado a la pauta.

Mientras se repite, **Ver resultado** abre el resultado anterior. Al completar
el registro, la misma cita apunta al nuevo resultado. Si la repetición se
descarta, caduca, se abandona o termina sin completar el registro, la cita
conserva el resultado previo. Los intentos cerrados quedan en el historial.
Cada cita aporta un solo resultado al plan. El botón depende de que el
servidor admita la operación.

## Rodaje pautado con el móvil

En **Mi semana → Ver entrenamiento**, la ficha de un rodaje de un solo tramo
continuo por tiempo ofrece **Registrar manualmente** y **Empezar con el
móvil** en Android e iOS. Ambas opciones abren la misma ejecución pautada
y conservan sus comprobaciones de revisión, acceso e historial. El GPS se
solicita al elegir el móvil. Android usa un servicio de ubicación con
notificación e iOS usa Core Location con autorización de uso e indicador
del sistema durante la sesión activa.

Dentro del rodaje, **Grabar con el móvil** es la acción principal junto al
objetivo y abre la grabación GPS. El temporizador y **Terminar serie** permiten
llevar la sesión manualmente.

El cronómetro empieza al obtener la primera posición válida y vuelve a
esperar señal tras una pausa. **Pausar**, **Terminar grabación** y salir del
ejecutor cancelan las actualizaciones de ubicación. Los cambios de señal
conservan el tiempo activo. Si falta un tramo de la medición, se muestra la
distancia parcial y el deportista puede llevar el tiempo al registro manual
para introducir una distancia conocida. La grabación guarda periódicamente
tiempo y distancia agregados en un borrador local por cuenta y ejecución.
Tras una interrupción, abre en pausa y pide revisar la distancia. Las
coordenadas se usan en memoria. El resultado confirmado sigue el contrato de
registro propio, con la distancia en metros, el tiempo en segundos y el
esfuerzo declarado en el cierre habitual.

La aceptación física compara ambos móviles en la calle 1 de una pista
medida. Se esperan señal y cronómetro, se corre con las pantallas
bloqueadas, se pausa y se comprueba la salida del indicador de ubicación.
Al reanudar se excluyen el tiempo y el desplazamiento de la pausa. Al terminar
se compara la distancia con las vueltas medidas y se revisa el resultado en
Mi semana. Para grabar simultáneamente, usar dos cuentas de Dev con pautas
independientes y comprobar ambos guardados.
La precisión y el consumo quedan pendientes de esa prueba.

## Carrera guiada con el móvil

Diseño aprobado el 23/11/2026 e implementado en la versión 1.30.0. El deportista
elige **Entrenar con el móvil** o **Registrar manualmente** en la misma pauta.
El guiado recorre los pasos prescritos en orden, incluidas recuperaciones
asociadas de pautas antiguas y fases editables de las nuevas. El título de la
sesión no determina distancias, duraciones ni descansos.

- **Tiempo.** El tramo avanza al llegar a la duración prescrita. Incluye el
  descanso parado y las recuperaciones por tiempo; **Pausar** detiene el reloj
  de sesión y el GPS.
- **Distancia.** En **Automático**, avanza con distancia fiable y permite
  pasar al siguiente tramo antes. En **Modo pista**, pulsa el botón de avance
  al cruzar la línea para registrar el parcial.
- **Hasta pulsar.** Calentamientos, cambios libres y otros pasos abiertos
  esperan al botón de avance. Si falta señal durante un tramo por distancia,
  se conserva el tiempo y se puede avanzar o continuar por la vía
  manual. El objetivo de distancia no se guarda como medición automática.
- **Siguiente tramo.** Durante la grabación, el botón permite cerrar un
  calentamiento, un descanso o una serie antes de llegar al objetivo y pasar
  al siguiente tramo con lo que se haya medido. En el último dice **Terminar
  tramo** y abre la revisión de la grabación.
- **Avisos.** Indican el inicio, los cambios de fase y el final de la sesión.
  Tonos diferenciados para fin de trabajo y fin de recuperación, con sonido
  y vibración según los ajustes. La cuenta atrás corta ayuda en recuperaciones
  por tiempo. Con un rango de ritmo, avisos opcionales ante una desviación
  sostenida y señal fiable. Los ajustes de voz se detallan más abajo.
- **Resultado.** Cada parcial se vincula al tramo de la ejecución original.
  Cambiar a registro manual conserva las mediciones disponibles como
  borrador. Los datos ausentes quedan pendientes de revisión y los tramos
  sin realizar no se marcan como completados. Al recuperar una interrupción,
  se recuperan los parciales y el tramo abierto queda en pausa. Si coinciden
  la vuelta y el final automático, solo se anota una transición.

La lógica de avance consume los [pasos actuales](RUNNING_STEPS_V2.md) y
recibe tiempo, posición y pulsaciones. El GPS, los avisos del sistema y la
persistencia son adaptadores del móvil. La presentación muestra tramo,
objetivo, avance y siguiente paso. El primer recorrido de validación cruza
una pauta antigua y una V2 con trabajo de 400 m, recuperación temporizada y
un paso abierto. Debe probar **Automático** y **Pista**, vuelta cerca del
final automático, pausa, pérdida de señal, paso a manual y avisos con la
pantalla bloqueada en iPhone y Android. Una prueba de dos repeticiones es
suficiente para verificar las transiciones físicas; se comprueba además una
pauta de diez repeticiones en pruebas automatizadas. Se conservan la
persistencia de resultados y las confirmaciones manuales existentes. Los
parciales del guiado entran como borradores editables antes del cierre.

### Voz y ritmo visible

- **Voz opcional.** El ajuste **Final de serie** anuncia su ritmo y
  **Parciales y final de serie** añade los cuartos del tramo por distancia:
  cada 50 m en 200 m o 100 m en 400 m. El aviso final absorbe el último
  parcial. El cambio de fase tiene prioridad y se omiten mensajes que quedarían
  demasiado juntos, sin reproducir avisos atrasados. En rodajes, el ajuste
  **Cada kilómetro** anuncia el ritmo. Falta comprobar música y auriculares
  durante la prueba física.
- **Ritmo de rodaje.** El panel muestra el ritmo medio tras medir al menos
  50 m con distancia fiable. Desde la versión 1.30.1, el ritmo reciente
  suavizado es la cifra principal, con su unidad al lado. El ritmo medio,
  el tiempo y la distancia ocupan un segundo nivel. Los avisos
  hablados usan un parcial medido; si la señal es débil se omite el ritmo y se
  conservan las alertas de cambio de fase que puedan determinarse.
- **Pantalla bloqueada.** La compilación incluye una actividad en directo
  para iOS 16.2 o posterior y actualiza la notificación del servicio de carrera
  en Android. Ambas muestran tiempo, distancia y ritmo, y añaden el objetivo
  restante en la pauta por fases. Los tramos por tiempo muestran minutos y
  segundos, por ejemplo «15:00 restantes». En iOS, la cuenta atrás se mueve
  segundo a segundo desde que se obtiene señal. WidgetKit usa la hora de fin
  del tramo, que conserva su duración medida al reanudar. Al pasar a un tramo
  por distancia o con avance manual, se muestra su objetivo. El ritmo encabeza
  la notificación de Android y es la cifra de mayor tamaño en la actividad en
  directo de iOS. En la 120 se acota el ancho del temporizador para que la
  tarjeta conserve el ritmo, la distancia y el tiempo de carrera al bloquear.
  La visibilidad depende de los ajustes del dispositivo. La actualización y los
  avisos con el bloqueo activo todavía requieren una prueba física en ambos sistemas.

## Fuerza en la pantalla bloqueada

**Mantener pantalla encendida** aparece directamente en la preparación. Al
empezar pasa a **Opciones de sesión**, con el valor elegido. Evita el bloqueo
automático mientras el entreno de fuerza está visible. Se activa
manualmente durante esa visita y libera la pantalla al ocultar la app, salir
o resolver la última serie. Herramientas comparte el control de pantalla.

Al ejecutar fuerza, la actividad en directo de iOS 16.2 o posterior y la
notificación nativa de Android muestran el ejercicio, la serie y el objetivo
prescrito. Durante el descanso añaden la cuenta atrás y muestran la siguiente
serie. Tocar la vista abre la ejecución autenticada. Su aparición y el nivel
de detalle dependen de los ajustes de pantalla bloqueada y notificaciones.
Android puede pedir permiso desde **Opciones de sesión**; el sistema retira
la cuenta atrás vencida si la app está suspendida. iOS conserva la siguiente
serie visible. El registro de resultados se hace desde el ejecutor.

La fecha límite se obtiene de la instantánea de descanso local y el Cubit
recalcula los segundos restantes al volver a primer plano. iOS y Android
pintan el reloj a partir de esa misma fecha. Se mantiene la condición de
descanso no saltable de EMOM. Los temporizadores internos de Tabata y AMRAP
conservan su vista y sus avisos actuales; la vista nativa consulta la serie
y el descanso gestionado por el ejecutor, sin GPS ni servicio persistente.
Los avisos sonoros durante el bloqueo no forman parte de esta vista.

En la 1.32.0 se observó en iPhone que la tarjeta podía mostrar `0:30` fijo
mientras el descanso seguía avanzando. Desde 1.32.1 el texto de WidgetKit
recibe un intervalo de cuenta atrás sin una pausa programada. La prueba
física compara el valor a varios segundos de distancia con la tarjeta
visible en el bloqueo o al abrir el centro de notificaciones.

## Carga real opcional en fuerza

Desde el 12/11/2026 el registro de una serie de fuerza permite indicar los
kilos usados con independencia de la carga prescrita. El campo empieza vacío,
incluso si se muestra un objetivo en kilos. Un campo vacío guarda ausencia de
dato y una carga explícita de 0 kg se conserva como tal. El RIR objetivo sirve
de referencia y el RIR real sigue siendo opcional. La corrección del historial
admite la carga en las mismas series y dentro del plazo habitual.

## UI-051 · Tabata continuo · 19/10/2026

Javier pide que pulsar Iniciar ejecute todo el Tabata automáticamente, con
opción de pausa. El ejecutor presenta un único reloj por bloque: tres segundos
de preparación inicial y ocho intervalos de veinte segundos de trabajo y diez
de recuperación. La recuperación final también forma parte del bloque: cuatro
minutos de protocolo, además de la preparación. No se repite la preparación
entre intervalos ni se espera a guardar cada resultado para arrancar el reloj
siguiente. Al terminar mantiene **Tabata completado** y **Continuar**: no monta
el bloque posterior hasta pulsarlo, evitando el inicio automático de un EMOM
posterior. Tampoco confirma la sesión.

**Pausar/Reanudar** conserva el punto exacto en preparación, trabajo o
recuperación. El reloj usa tiempo monotónico durante el montaje y una
instantánea local para recuperar la fase al volver. Si se salió con el reloj
corriendo, cuenta el tiempo transcurrido; si estaba pausado, no consume tiempo.
Los avisos reutilizan sonido/vibración de la sesión y anuncian la fase actual,
sin reproducir en ráfaga señales de fases pasadas al recuperar el reloj.
No se acredita ejecución continua en segundo plano con el sistema suspendido
ni avisos con la aplicación cerrada; la aceptación física sigue pendiente.

Cada trabajo terminado conserva veinte segundos medidos en un borrador local,
sin enviar automáticamente resultados deportivos al servidor. La última serie
se resuelve después de su recuperación para mantener el bloque visible hasta
el final. **Series y registros** permite revisar esos tiempos y completar carga
o esfuerzo cuando corresponda, antes de confirmar la sesión. No se rellenan
estos datos a partir de la pauta. Un fallo al conservar el progreso pausa el
reloj con aviso y permite reintentar sin saltar al intervalo siguiente.

El cambio afecta solo a la ejecución Tabata de la app del deportista. Conserva
plantillas, prescripciones, otros formatos, permisos y contratos del servidor.
Las pruebas cubren las ocho rondas, recuperación final, pausa en las tres fases,
restauración durante recuperación y con reloj corrido, guardado lento,
fallo/reintento local, datos pendientes de confirmar y 320 px con texto doble.
Verificación: `flutter analyze --no-pub` limpio; batería completa de raíz con
983 pruebas correctas y una omisión existente; 65 pruebas del ejecutor/Tabata
correctas, incluida la regresión Tabata seguido de EMOM. Pendiente probar el
recorrido en un dispositivo físico.

**Ampliación UI-022, 09/10/2026:** Javier confirma descartar también series
registradas de una sesión en curso. Flecha y botón inferior ofrecen Salir sin
guardar, con confirmación/conexión y restauración de la cita a pendiente.
El historial cerrado está protegido. Retomar y abandonar conservando resultados
mantienen su contrato. [Implementación y pruebas](UX_REVIEW_2026_10_09.md).

## Ampliación UI-020: tiempo realizado y flecha

Javier muestra un reloj de 20 segundos finalizado que escribe `20` en Tiempo
realizado (min:seg); la validación lo rechaza. Los input formatters solo actúan
al escribir con el teclado, no al asignar el texto del controlador. El objetivo
inicial y los segundos emitidos por el reloj se formatean ahora como min:seg:
`20 → 0:20`, `90 → 1:30`, `3601 → 60:01`. No se interpretan segundos reales como
dígitos de teclado. La confirmación conserva 20, 90 y 3601 segundos en el contrato
de resultados; escribir manualmente 20 sigue convirtiéndose en 0:20.

La flecha ofrece **Seguir aquí**, **Salir y retomar después** y **Abandonar y
conservar lo realizado**. La última opción reutiliza el mismo diálogo de motivo
y la misma operación que el botón inferior. Cancelar el motivo o fallar el
guardado impide salir y mantiene el borrador; el abandono confirmado o encolado
conserva las series y permite volver. Los dos diálogos admiten desplazamiento
con texto grande. No hay eliminación de series, descarte de historial ni cambio
en la interpretación de las sesiones por los motores.

El guard compartido incorpora un callback opcional de confirmación, después de
sus controles existentes de estado ocupado y guardado de borrador. Se conserva
el router y la confirmación predeterminada de los formularios de app/admin.

Verificación del 08/10/2026:

- Las cuatro regresiones de valor inicial/reloj rechazaban el formato anterior;
  las de abandono desde atrás no encontraban la opción antes del arreglo.
- **30 pruebas específicas correctas** de ejecución, guard y formato: incluye
  guardado sin reescribir, 20 manual, motivo, cancelación, error/reintento,
  sincronización pendiente y 320 px con texto doble.
- Análisis limpio en app, admin y entrena_ui. Baterías completas: **630**, **91**
  y **6** correctas; se mantienen las omisiones exclusivas web y captura optativa.
- Recorridos de sesión con repositorio de prueba. No hay cambios SQL ni se
  acredita aquí una prueba autenticada nueva del servidor.
- Las fotos, Inicio/Mi plan, negocio y motores no se modifican. Javier confirma
  escucha en navegador Android. IOS-002 acredita por separado que actualizar y
  reconstruir la copia antigua del Mac resuelve el silencio del simulador,
  con escucha confirmada por Javier; los dispositivos físicos quedan pendientes.

## Alcance original de UI-019

## Abandono: fallo reproducido y corrección

El vídeo de Javier muestra una ejecución abierta con todas las series resueltas,
esperando RPE y confirmación final. El botón de abandono se ocultaba porque su
visibilidad dependía de tener una serie pendiente o estar descansando. La
regresión nueva falla antes de corregirlo: no encuentra el botón de abandono.

El criterio ahora es el estado `inProgress` de la ejecución. Se puede abandonar
antes de registrar trabajo, a mitad, durante el descanso y esperando el cierre
final. Se reutiliza el diálogo existente con motivo obligatorio. Resolver las
series no equivale a cerrar la sesión; abandonar no exige declarar RPE.

La operación existente conserva las series confirmadas, sus resultados y las
omisiones; tampoco convierte las pendientes en resultados inventados. Un error
mantiene abierta la sesión y conserva el borrador de la pantalla para reintentar.
El cierre encolado muestra su sincronización pendiente. El retorno sigue usando
`go_router` y una sesión terminal no pregunta de nuevo si se quiere retomar.

## Qué significa cada salida hoy

| Acción | Estado y datos |
| --- | --- |
| Seguir entrenando / Seguir aquí | Cancela el diálogo y permanece en la pantalla. |
| Salir y retomar después | Mantiene la ejecución en curso y las series confirmadas. Los campos no confirmados en pantalla no se registran. |
| Abandonar la sesión definitivamente | Cierra esa ejecución con motivo y conserva lo confirmado para consultar el historial. |
| Finalizar sesión | Confirma el cierre normal con el RPE obligatorio y las notas introducidas. |

En Mi semana, una ejecución abandonada conserva su referencia y abre
**Ver resultado**, mientras que una ejecución en curso ofrece **Continuar
sesión**. La migración `20260921004000_weekly_workout_schedule.sql` sincroniza
el estado de la cita con el de la ejecución. Abandonar una sesión no pausa ni
abandona toda la preparación. Los motores mantienen su interpretación existente
del estado y del motivo; no se cambian sus políticas en esta tarea.

Javier propuso valorar una salida más clara con opciones de retomar, abandonar
conservando resultados y salir sin guardar. UI-020 incorpora seguir, retomar y
abandonar desde la flecha. Ese cierre dejó pendiente el contrato de Salir sin
guardar. UI-022 lo implementa después de que Javier autorice incluir las series
registradas: descarta únicamente la ejecución en curso, protege el historial
cerrado y devuelve su cita a pendiente. No se trata como un abandono ordinario.

## Caducidad de sesiones en curso · 10/11/2026

Una ejecución en curso se puede retomar durante 24 horas desde que se inició o
desde la última serie, agregado AMRAP o corrección registrados en el servidor.
El descarte automático utiliza la misma operación que el descarte explícito.
Elimina los resultados del intento sin sumar actividad al historial, volumen
ni avance. Si había una cita, vuelve a pendiente con la misma pauta. Los
identificadores de descarte permiten depurar operaciones tardías sin conservar
resultados. El proceso programado se activa por entorno y comprueba el plazo
de nuevo bajo bloqueo antes de borrar.

Al volver a la app, si el servidor ya descartó la ejecución, el ejecutor
muestra la salida y limpia sus borradores locales. Una consulta que falla sin
conexión conserva el borrador. Los datos exclusivamente locales no renuevan el
plazo del servidor.

En EntrenaOP Dev, el trabajo `workout-expiration` revisa la caducidad cada
minuto. La primera ejecución verificada descartó siete entrenamientos que
seguían abiertos y habían superado el plazo.

## Una sesión abierta por cuenta · 12/11/2026

Inicio consulta las ejecuciones abiertas de la cuenta. Si la tarjeta del día
seleccionado ya ofrece retomar una ejecución concreta, ese botón es su único
acceso en Inicio. Las demás ejecuciones abiertas aparecen encima del
calendario. Cada botón abre la ejecución original. Inicio actualiza el estado
al volver a la pantalla o recuperar la app en primer plano.

La comprobación del servidor impide que un inicio manual deje una segunda
sesión abierta. Ante un conflicto, el deportista puede retomar la anterior
o confirmar su descarte y reintentar el inicio solicitado. Las ejecuciones
abiertas previamente se pueden resolver sin borrado por migración. Una
importación que crea y finaliza el resultado en la misma transacción no ocupa
una plaza de sesión abierta.

La caducidad de 24 horas incluye las ejecuciones con vídeos privados. Al
descartarlas, los vídeos de técnica conservan su vínculo con la pauta y los
permisos de propietario y entrenador. Se desvinculan las referencias a la
ejecución y sus series, que se eliminan.

## Mi semana: ancho disponible

El segundo vídeo muestra la franja de días ocupando solo parte del contenido.
El ancho de cada día estaba limitado a 74 px. La regresión a 800 px reproduce
554 px ocupados frente a los 768 px disponibles.

Se elimina ese máximo y se reparte el ancho entre los siete días, dentro del
contenido existente de hasta 920 px. El mínimo respeta el tamaño del texto:
en ventanas estrechas o con texto ampliado se mantiene el desplazamiento
horizontal para que los días sigan legibles y seleccionables. Se conservan
colores, tarjetas, alturas, separaciones y selección.

Captura del widget actual a 800 px, con datos de prueba y sin cuenta:

![Mi semana utiliza el ancho del contenido](visual-audit/session-controls-2026-10-08/semana-ancho-800.png)

También se conservan capturas de 390 y 1200 px. No proceden de un rediseño ni
de imágenes generadas. Los vídeos personales permanecen fuera de Git.

## Cuenta final de trabajo: 3, 2, 1

Javier confirma empezar el aviso cuando quedan **tres segundos**. Las cuentas
con duración objetivo emiten un pitido breve en 3, 2 y 1, seguido del sonido
de final existente. Se aplica a series por tiempo, ventanas de rendimiento,
EMOM y el reloj global AMRAP. Reutiliza el WAV breve de preparación y el mismo
reproductor, preferencias y manejo de fallos; no añade paquetes ni descargas.

Pausar/reanudar no repite el segundo anterior; repetir permite una cuenta nueva.
Restaurar no reproduce pitidos pasados. Una actualización tardía emite solo el
segundo actual o el final, sin una ráfaga de avisos atrasados. En intervalos de
uno a tres segundos el inicio tiene prioridad y solo avisan los segundos
restantes posteriores; nunca se solapan inicio y cuenta final.

El descanso conserva mitad, diez segundos y final. Los cronómetros sin duración
objetivo no inventan un final. Los pitidos siguen sin confirmar resultados por
el usuario ni garantizar reproducción con la aplicación suspendida.

## Verificación y límites

- Análisis de la app limpio. Batería completa: **621 pruebas correctas**, una
  exclusiva de web omitida en VM, como antes.
- **49 pruebas específicas** de ejecución, semana, cuenta atrás y adaptador de
  audio correctas; otras **15 comprobaciones** de semana/diálogo correctas tras
  actualizar el texto de avisos y generar las capturas.
- Abandono antes de confirmar, parcial, todas completadas y todas omitidas;
  cancelación sin enviar, motivo, fallo/reintento, cierre encolado y retorno.
- Ancho 390/800/1200 px y selección de domingo; 320 px con texto doble y
  desplazamiento horizontal sin errores.
- Pitidos finales, pausa/reanudación/repetición, restauración, tiempos cortos y
  salto al final. Banco manual actualizado y compilado en web. Intervalo real
  de cinco segundos en Chromium: ocho reproducciones aceptadas (preparación
  3/2/1, inicio, cuenta final 3/2/1 y final), sin errores ni avisos en consola.
  Acredita aceptación del reproductor, no una valoración humana del sonido.
- Los recorridos de abandono usan un repositorio de prueba. El contrato SQL
  existente se ha leído, sin modificar ni ejecutar migraciones ni acreditar
  otra prueba autenticada de servidor.
- Alcance localizado de la app. No hay cambios de dependencias, admin, paquetes
  compartidos, motores, datos, permisos ni producción. Se conservan los límites
  nativos de UI-018: una compilación web no acredita iOS/Android físico.

![Preparación, inicio, tres pitidos y final reproducidos](visual-audit/session-controls-2026-10-08/audio-3-2-1.png)

IOS-002 completa después la comprobación del audio en Mac/simulador. El siguiente
recorrido es comprobar sonido/vibración en dispositivo físico cuando esté
disponible. UI-020 cierra las opciones de la flecha, conservando separado el
descarte de sesión en curso, ampliado después mediante UI-022.

## RPE entero · acuerdo del 16/10/2026 (STR-034)

Javier confirma usar valores enteros del 1 al 10 para el RPE que introduce el
usuario, incluido el esfuerzo por serie o tramo. Se retiran las opciones de
medios puntos en la experiencia de registro. El RPE global de sesión y el de
un control de 2 km ya utilizaban enteros; se busca coherencia en la interacción.

UI-047 implementa el acuerdo en las pantallas de entrenamiento en curso,
resultado deportivo y corrección del historial reutilizando el selector existente.
Los decimales históricos y borradores se conservan hasta que el usuario cambie
expresamente ese RPE; editar otro dato no los redondea. No redefine reglas
deportivas ni modifica la escala de RIR. Análisis limpio, 85 pruebas relacionadas
y 896 completas correctas, con una omisión existente. Detalle en
[VISUAL_DESIGN.md](VISUAL_DESIGN.md), UI-047.

## RIR entero y sujeciones · acuerdo del 16/10/2026 (STR-035)

Javier confirma introducir RIR enteros de 0 a 10, con «No lo sé» como ausencia
de dato, distinta de cero. El RIR solicitado y el realmente declarado siguen
siendo datos diferentes. La decisión amplía STR-034 sin modificar los umbrales
del motor ni redondear silenciosamente históricos o borradores con decimales.
No exige convertir todas las columnas/tipos numéricos en enteros.

El chat que rediseña el ejecutor recibe también la corrección de pertinencia:
una sujeción por duración no solicita RIR ni segundos hipotéticos de reserva;
se conservan duración válida, postura y RPE cuando lo contemple el protocolo.
No se convierte un RIR antiguo en RPE ni se inventa una respuesta faltante.
Un bloque con reloj puede contener repeticiones dinámicas donde sí proceda RIR:
la decisión depende de la medición e intención, no solo de tener temporizador.

La revisión debe alcanzar los controles y validaciones afectados de registro,
calibración, edición y corrección, según el alcance real de cada tarea. Los
datos heredados incompatibles se identifican antes de decidir su tratamiento;
ocultar un campo no acredita que el contrato esté corregido. La implementación
y sus regresiones se desarrollan en UI-048, descrita a continuación; el acuerdo
original no acreditaba todavía código modificado ni pruebas nuevas.

Javier plantea revisar después el algoritmo. Se mantiene como revisión
separada del contrato de entradas, calibración, adaptación y coordinación con
carrera; no autoriza reescribir progresiones mientras se corrigen los controles.

## RIR entero y aplicación por tarea · UI-048 · 16/10/2026

Javier confirma RIR enteros de 0 a 10. «No lo sé» sigue siendo `null`; cero
significa que no quedaban repeticiones completas. La interfaz nueva no ofrece
medios puntos, pero un decimal histórico o restaurado se conserva hasta que el
usuario lo cambie expresamente. Los tipos numéricos y los motores no se redondean.

`supportsRirForTask`, en workout_core, alinea medición e intención: REPS,
LOAD_REPS y REPS_IN_TIME de trabajo pueden usar RIR si el protocolo no selecciona
otro esfuerzo. Control, práctica, duración, distancia y circuitos cronometrados
no reciben RIR por tener reloj. No se infiere una equivalencia en segundos ni
se añade RPE automáticamente. Duración válida, postura y RPE continúan según el
protocolo tipado existente.

El control ya existente de esfuerzo se comparte desde workout_editor_ui entre
calibración, editores personal/ADMIN, ejecutor, rendimiento y corrección. El
serializador de nuevas prescripciones descarta RIR incompatible sin mutar el
borrador local; las plantillas y resultados antiguos no se migran. En una sesión
heredada de duración no se pide ni se envía RIR nuevo, y la validación de
confirmación rechaza RIR incompatible sin mutar el borrador. Corregir otro campo de un
resultado histórico conserva su RIR anterior, incluso si pertenece a una tarea
que ya no debe solicitarlo. No se exige esfuerzo inventado para cerrar una serie.

Se conservan las comparaciones del servidor: estar por debajo del RIR pautado
contribuye a dificultad; la regla adicional de volumen requiere exposiciones
comparables muy fáciles (RIR al menos 6), junto al resto de condiciones. Los datos
desconocidos siguen sin acreditar tolerancia ni justificar una progresión.
No se modifica el coordinador ni el motor de carrera.


Contraste en entrenaop-dev mediante SELECT sobre las funciones existentes, sin
escrituras: para trabajo válido y objetivo RIR 3, cero y dos clasifican como
dificultad, tres y seis como tolerado, y `null` como desconocido. El decimal
heredado 2,5 sigue siendo válido y no se redondea. La validación tipada rechaza
RIR en DURATION, admite RPE en la sujeción que lo prescribe y admite RIR en
REPS_IN_TIME. No se necesita migración para esta alineación de las apps.


Validación del bloque: análisis sin incidencias en deportista y ADMIN, 906
pruebas completas del deportista y 109 de ADMIN correctas (una omisión existente
en cada batería), más 11 pruebas de controles compartidos. La ejecución final
del deportista recompila desde caché vacía y sin procesos de pruebas solapados;
se descartan los registros mezclados de una ejecución anterior cancelada.
Las regresiones cubren cero/ausencia, decimales heredados, RIR de duración no
confirmable, repeticiones con reloj, corrección de otros datos y ancho estrecho
con texto ampliado. Aceptación visual en iPhone pendiente. Se conserva STR-035,
incorporada desde el acuerdo del otro chat, y se implementa mediante UI-048.

## Inicio de sesiones e iconos de modalidad

La vista previa de la biblioteca ofrece «Empezar sesión» para fuerza, carrera y
sesiones híbridas. En la ejecución, los tramos compatibles conservan el inicio
con GPS y el registro manual. Las pautas de agenda con acciones directas de
GPS y registro manual conservan esos accesos. La biblioteca, el selector de
sesión de agenda y las vistas previas representan fuerza con una pesa, carrera
con un corredor e híbrida con ambos. La clasificación deriva de los formatos
de bloque. Un calentamiento o una vuelta a la calma de carrera no hacen que la
sesión sea híbrida. Los filtros y la navegación del editor mantienen sus criterios.

## SES-LOCAL · Sesión iniciada, sin cobertura y con pantalla bloqueada

### Preparar y empezar son pasos distintos

En una sesión nueva se lee la pauta de la ficha. «Antes de empezar» trabaja
en memoria. La flecha, el gesto atrás y el cierre de la app dejan intactos el
historial, el intento anterior y la programación del día. No se reserva una
ejecución en el servidor, no se marca una sesión para retomar y no se inicia
el reloj. El abandono, el descarte y la detección de otra sesión abierta se
reservan para cuando procedan en el flujo de inicio o ejecución.

«Empezar entrenamiento» confirma una sola vez. Cada entrada conserva sus
controles de acceso e inicio, incluida la revisión de la pauta del preparador.
La ejecución recibida manda sobre la plantilla. Se traducen los descansos
locales a las series definitivas del bloque equivalente y se guardan por
cuenta y ejecución. Al continuar una ejecución previa se utilizan los datos
guardados. Una sesión creada por una versión anterior se conserva y se abre
como sesión en curso aunque aún no tenga series completadas.

### Durante el entrenamiento

El alta y la primera apertura necesitan conexión. Una vez recibida la ejecución,
el repositorio del ejecutor guarda la prescripción por cuenta y sesión. La
preparación permite consultar bloques, rondas, objetivos y descansos. La
elección se conserva al retomar. Desde Inicio se puede abrir la sesión local
aunque la consulta del resumen esté esperando. Las imágenes y los vídeos
remotos dependen de su disponibilidad.

EMOM, Tabata e intervalos de duración determinada admiten **Continuo** y
**Confirmar cada cambio**. En manual se espera en el límite entre intervalos.
Fuerza, distancias, registro de rendimiento y vueltas AMRAP conservan su
registro específico. Las sesiones antiguas en curso conservan su avance previo.

En cada minuto del EMOM, **Hecho** deja el tiempo restante para descansar. Se
ven el ejercicio actual, el objetivo, el reloj y una indicación del siguiente.
Si cambia el ejercicio, **Después** incluye un acceso a su ficha técnica.
Si se repite, basta la ficha de la cabecera. En el descanso entre series se
puede tocar la tarjeta del próximo ejercicio. Consultar una ficha conserva el
avance del reloj y los resultados pendientes.
**Pausar** y **Reanudar** están disponibles en trabajo y recuperación. Se separan
los botones **Hecho** y **Pausar** para distinguirlos al entrenar. Al pulsar
**Hecho**, la recuperación anticipada conserva el minuto. El reloj anuncia los
tres últimos segundos y el siguiente ejercicio. El final del trabajo se avisa
una única vez si el descanso comienza por tiempo. El lector de pantalla anuncia
el cambio de fase y permite consultar el reloj sin anunciar cada segundo.
El bloqueo de pantalla mantiene el reloj en marcha. Al volver se calcula la
fase por tiempo transcurrido, se recuperan los
intervalos vencidos en una sola escritura y se avisa solo de la fase actual.
La suspensión del proceso puede impedir sonidos y vibración. La pausa explícita
conserva el tiempo acumulado incluso al desmontar el ejecutor.

Las series vencidas son borradores. El deportista puede revisar una serie,
corregirla o confirmar en conjunto los objetivos pendientes si los cumplió.
Cuando se pueden confirmar juntos, la acción principal se separa de
**Revisar series**, que lleva un borde y ocupa el mismo ancho. Si faltan
datos para confirmar el bloque, la revisión pasa a ser la acción principal.
El reloj no atribuye cargas ni esfuerzo. Confirmar resultados y finalizar la
sesión son dos acciones distintas.

Las operaciones confirmadas entran en la cola de la cuenta antes de enviarse.
Cada operación conserva su identificador de reintento y el orden de registro.
Los acuses se incorporan a la copia antes de retirar la operación. Al finalizar
sin red se muestra el resumen local y se reintenta la entrega con la app abierta
y la misma cuenta. El servidor sigue validando el acceso, el historial y los
resultados. El descarte definitivo requiere confirmación remota.

Javier confirma en iPhone el 28/12/2026 el inicio explícito de sesión y el
funcionamiento del EMOM. Las pruebas automatizadas cubren además la vuelta
desde preparación, la recuperación local y el reintento de la sincronización.
La comprobación física en Android sigue pendiente.

Para comprobarlo en móvil, abrir un EMOM de 12 minutos, activar modo avión
durante el primer minuto, bloquear varios minutos y comprobar la serie y los
segundos al volver. Pausar en recuperación, bloquear, volver y comprobar que el
tiempo está congelado. Reanudar, salir, recuperar desde Inicio, corregir una
serie y cerrar sin red. Al reconectar, verificar un único cierre y 12 registros
en el historial de la cuenta. Repetir en Android e iOS con la revisión instalada.
