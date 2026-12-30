# EntrenaOP · Prueba cerrada de Android

## Ficha de Google Play

Borrador local para contrastar con la entrega firmada. Revisar las fuentes
de los baremos activos antes de guardar en la consola.

**Nombre** · EntrenaOP

**Descripción breve**

Prepara tus pruebas físicas con sesiones de fuerza y carrera para oposiciones.

**Descripción completa**

Organiza tu semana, consulta tus marcas y prepara tus pruebas físicas por
tu cuenta o con tu preparador.

Antes de entrenar, revisa los ejercicios, las series y los descansos.
Durante la sesión verás el objetivo actual y el siguiente ejercicio.
En un EMOM puedes dejar que el reloj marque los cambios y revisar las
repeticiones al terminar.

Si pierdes la cobertura una vez iniciado el entrenamiento, puedes continuar
y sincronizar tus resultados al recuperar la conexión.

Si entrenas con un preparador en EntrenaOP, consulta sus indicaciones y
las sesiones que te asigna.

Para mayores de 18 años. EntrenaOP es una aplicación independiente.
No representa a las Fuerzas Armadas ni a ningún organismo público.
Los resultados son orientativos. Consulta las bases de tu convocatoria.
Referencia para los baremos de la Orden DEF/15/2026 en
https://www.boe.es/eli/es/o/2026/01/13/def15

## Estado en Play Console · 29/12/2026

Esperar a que estén listos los vídeos antes de enviar a revisión o invitar.
El panel inicial indicaba 1 de 12 tareas de configuración completadas,
0 participantes y versión anterior 126 en la lista de últimas subidas.
España se ha guardado como único territorio. En Alpha se ha sustituido
la 57 por la 130 y después por la 131. Tras recargar, el borrador
1.53.0 (131) contiene únicamente la 131 con las notas en español.
Las anteriores permanecen en la biblioteca.
No se han importado listas, enviado la versión a revisión ni activado la prueba.

## Antes de invitar

1. Abrir [Play Console](https://play.google.com/console/) con la cuenta de desarrollador existente. Seleccionar EntrenaOP y revisar el panel, las verificaciones de cuenta y el código más alto de todos los canales, incluidos borradores. Identificador de la app `com.entrenaOp.entrenaop`. No crear otra cuenta de desarrollador.
2. Completar las tareas que muestre el panel. Revisar ficha, contacto, categoría, anuncios, clasificación, edades, declaraciones de salud, funciones financieras y relación con organismos públicos. Revisar también el estado de comerciante y los avisos bancarios. No dar por resueltas las advertencias históricas ni suponer que todas bloquean la prueba.
3. Contrastar [el inventario de datos](STORE_PRIVACY_REVIEW.md) con la versión que se va a probar. Completar Seguridad de los datos. Desde un navegador sin sesión, comprobar política pública, condiciones y que la baja funciona contra el mismo entorno que la app. Abrir también los enlaces desde Android. La portada comercial puede esperar. Evitar datos personales reales de entrenamiento en desarrollo y revisar que las cuentas estén aisladas.
4. En Acceso a la aplicación facilitar a Google una cuenta exclusiva de revisión con datos ficticios que funcione durante toda la revisión, instrucciones y acceso a funciones restringidas sin compras ni intervención manual. Guardar credenciales solo en el campo privado de la consola. Probar desde una instalación limpia.
5. En Pruebas y lanzamiento → Prueba cerrada, gestionar un canal para España si todos tienen cuenta de Play española. Ajustar países según el grupo. Configurar el canal de comentarios y una lista privada de cuentas de Google de Play Store. Añadir 15–18 si es posible, guardar y seleccionar la lista. No guardar correos en Git ni repartir la lista entre participantes.
6. Crear versión en ese canal con el paquete firmado y código libre superior al anterior. Revisar avisos, permisos, compatibilidad, informe previo al lanzamiento y resumen de publicación. Enviar los cambios de prueba a revisión cuando estén verificados. Comprobar si la publicación gestionada exige publicar los cambios aprobados. No promover a producción.
7. Cuando esté disponible, copiar el enlace de participación de la pestaña Testers del canal cerrado. Validar primero con una cuenta elegible que pertenezca a la lista, instalar desde Play y contrastar la versión en el móvil. Compartir el enlace y [el texto breve](PRUEBA_ANDROID.txt) por privado. Si falla, revisar cuenta de Play, lista, país, disponibilidad, canal interno y dispositivo compatible antes de desinstalar o perder datos locales.

## Candidata en Alpha · 29/12/2026

Android 1.53.0 (131), revisión 65e19ca1, desarrollo.
Paquete local build/EntrenaOP-1.53.0-131-Dev-Cerrada.aab. SHA-256
f13a7aaf52c59cefd78ef58d5cc3df1f1f9ea57fe62452c71ae6c46456d07d1d.
Verificadas firma, integridad, entorno, revisión y adult_confirmed en
las tres arquitecturas. Cinco pruebas de registro y perfil superadas.
Pendiente instalación limpia en Android.

## Candidata sustituida · 29/12/2026

Android 1.53.0 (130), revisión `22288595`, desarrollo. Paquete local
`build/EntrenaOP-1.53.0-130-Dev-Cerrada.aab`. SHA-256
`27E22A0D04CC2BEBA1375E2CCB3DE5DCD5F3A118BF9D8B01DFD18A001BC434C8`.
Firma cotejada con la huella de beta, integridad del archivo y revisión y
destino comprobados en las tres arquitecturas. Google Play ha procesado
el archivo como 130 (1.53.0). No se ha distribuido esta candidata.

El manifiesto incluye dos [servicios de primer plano](https://support.google.com/googleplay/android-developer/answer/13392821?hl=es).
Preparar demostraciones con una cuenta de prueba, sin rutas ni notificaciones
personales visibles. Revisar cada vídeo frente a la versión instalada antes de
facilitar el enlace a Google.

| Tipo y función | Recorrido que debe mostrar el vídeo | Impacto de una interrupción |
|---|---|---|
| Ubicación · carrera | Iniciar la carrera con GPS, mostrar el aviso al salir de la app, volver y detener el registro | El recorrido y la distancia pueden quedar incompletos |
| Uso especial · reloj | Iniciar el temporizador de intervalos, mostrar la cuenta atrás con pantalla bloqueada, el cambio de fase y la parada | Podrían perderse los avisos que marcan el cambio de ejercicio o descanso |

Texto sugerido para las notas de la versión:

> Prueba la preparación de sesiones, ajusta los descansos y utiliza el temporizador por intervalos. Puedes continuar un entrenamiento empezado si pierdes la conexión. Cuéntanos si al recuperar la cobertura ves algún resultado incompleto o repetido.

## Material para los formularios

**Estado de preparación.** Panel general en 10 de 12. Guardadas la categoría
«Salud y fitness», la declaración de salud «Actividad y forma física»,
la ausencia de anuncios, funciones financieras y vinculación gubernamental
y el cuestionario IARC (PEGI 3 preliminar). Revisar compras digitales en
IARC si se habilitan en otra compilación. La clasificación no determina
el público objetivo. Play confirmó solo «A partir de 18 años» con restricción
de acceso a usuarios identificados como menores. Guardado sin enviar.
Este filtro no detecta todas las edades incorrectamente declaradas.

La 131 incluye la declaración de edad. Antes de distribuir, comprobar
Trainer y validar las altas de prueba. Aplicar en Dev la migración
20261229160000 y conectar before_user_created_adult en Before User Created
solo cuando los clientes sean compatibles. Probar altas con y sin confirmación,
límites de fecha de nacimiento, acceso de cuentas previas y baja. El ensayo
SQL con reversión se ejecutó en PostgreSQL aislado. Revisar también la
clasificación de Apple antes de distribuir iOS.

La declaración de comerciante de la app está guardada en el resumen sin
enviar a revisión. Play confirmó la publicación de ayuda@entrenaop.es y
https://entrenaop.es/ sin teléfono de soporte. No se modificaron los
[datos públicos del perfil](https://support.google.com/googleplay/android-developer/answer/17594752?hl=es).
Añadir el enlace opcional de condiciones cuando funcione. Verificar los avisos del directorio y del contacto con
preparadores incluidos en la 130 antes de distribuirla.

Play muestra Seguridad de los datos y la política de privacidad de
https://entrenaop.es/privacidad-app/ en Completadas. Se confirmó «No» al reabrir ID de publicidad.
La 131 no declara AD_ID y no invoca collectDeviceIdentifiers desde Dart.
Guardada la justificación de ubicación precisa para el seguimiento en
tiempo real de carreras. Solo queda en Requiere atención la declaración
de servicios en primer plano, pendiente de los vídeos de GPS y reloj.
El Android no estaba conectado. Se comprobó de nuevo la huella SHA-256
del paquete de la versión 130.
Las instrucciones y los plazos de baja ya están publicados en
[la página de baja](https://entrenaop.es/baja/).

**Seguridad de los datos.** Borrador guardado en Play con recogida de datos,
registro mediante correo y contraseña, cifrado en tránsito, nombre,
correo, ID de usuario y enlace a `https://entrenaop.es/baja/`. Se
comprobaron los siete valores por exportación. El portal sigue en Dev,
revisión 22288595, igual que la app. La propuesta local
`build/Play-130-seguridad-29-revisado.csv` conserva esos valores y tiene
86 respuestas de 782 filas y 15 tipos propuestos. Incluye la búsqueda
y los favoritos del directorio y los diagnósticos de soporte voluntarios.
El recuento incluye opciones excluyentes, no mide el porcentaje completado.
Importado, exportado y cotejado sin diferencias en las 86 respuestas.
Guardado en la vista previa sin envío. Antes de enviarla, contrastar en Android recogida opcional,
transferencias, diagnósticos, compras y archivos con la
[matriz de privacidad](STORE_PRIVACY_REVIEW.md). La compra nativa está
desactivada en Android release Dev, pero eso no descarta que la cuenta
reciba información de suscripciones de otras plataformas. Contrastar el
CSV con una exportación reciente antes de importar porque la
[importación sustituye respuestas](https://support.google.com/googleplay/android-developer/answer/10787469?hl=es).

**Datos de inicio de sesión.** Cuenta exclusiva creada en Dev. Probados
el inicio con contraseña, la consulta de Pro y el acceso a once sesiones
públicas, incluida «Primera sesión · Fuerza base», y al vínculo con un
preparador ficticio de una plaza, sin directorio. Se cerró la sesión
de comprobación. Revisar la vigencia de ambos accesos antes del 27/06/2027.
Play confirmó el guardado del acceso del deportista y las instrucciones en
inglés. No se compartió la cuenta del preparador. Sin Android conectado,
queda repetir la entrada desde una instalación limpia y recorrer las
funciones restringidas antes de distribuir. No reutilizar esta cuenta de
Dev en producción. [Guía para revisión](https://support.google.com/googleplay/android-developer/answer/15748846?hl=es).
Recorrido de referencia:

> Enter the email and password provided above and tap “Entrar en EntrenaOP”.
> Open “Biblioteca” to browse exercises and “Entrena” to start a workout.
> Open “Preparador” to check the example coaching relationship. To see the
> subscription status, open “Perfil”, then “Ajustes” and “Mi suscripción”.
> Pro access is already enabled. No purchase is required.

**Descripción de la ficha.** Verificar si se indican la independencia
y las fuentes de los baremos. Para los dos catálogos de Defensa presentes
en la 130, texto propuesto conforme a la [guía de Google](https://support.google.com/googleplay/android-developer/answer/9514050?hl=es):

> EntrenaOP es una aplicación independiente de preparación física. No
> representa a las Fuerzas Armadas ni a ningún organismo público. Los
> resultados son orientativos. Puedes consultar los baremos de referencia
> de la Orden DEF/15/2026 en https://www.boe.es/eli/es/o/2026/01/13/def15.

Revisar por separado las fuentes de otras convocatorias visibles. No
atribuir a Defensa los baremos de otras instituciones.

## Seguimiento

El mínimo son **12 personas inscritas cada una durante al menos 14 días seguidos** al solicitar acceso. Estar en una lista o instalar un APK por cable no acredita participación. Quien sale y vuelve empieza de cero para su propia cuenta. Un sustituto no hereda días. Si quedan doce con continuidad suficiente, la salida de un participante adicional no borra el tiempo de los demás. Usar el contador de Google como referencia.

| Momento orientativo | Responsable de la prueba |
|---|---|
| Inicio | Anotar fecha, versión y número de inscritos que refleja Play. Resolver accesos. |
| Días 3–5 | Recoger problemas de registro, navegación y primer entrenamiento. Priorizar bloqueos, pérdida de datos y privacidad. |
| Días 7–10 | Revisar contador, comentarios privados y estabilidad. Si hay correcciones, actualizar el mismo canal y pedir que repitan el caso sin salir de la prueba. |
| Días 12–14 | Recoger una dificultad y una mejora por persona cuando sea posible. Contrastar resultados con la versión instalada. Mantener el grupo hasta la decisión. |
| Cuando Google lo habilite | Panel → Solicitar acceso a producción. Documentar reclutamiento, uso observado, ejemplos de comentarios, cambios realizados, público, utilidad y motivos para considerar lista la app. Si faltan pruebas, continuarlas. El acceso no publica la app automáticamente. |

Registrar fuera de Git solo lo necesario. Ejemplo de cabecera para las incidencias:

    Fecha | Alias | Android y modelo | Versión | Pasos | Esperado | Observado | Impacto | Corrección y nueva prueba

La frecuencia propuesta es orientativa. Google evalúa la participación real y puede pedir más pruebas. No exige una reseña pública ni fija en la guía una frecuencia diaria. No pedir compras, valoraciones positivas ni capturas con datos identificativos.

## Fuentes de Google

- [Requisitos de participación y solicitud de acceso](https://support.google.com/googleplay/android-developer/answer/14151465?hl=es)
- [Canales, listas, incompatibilidad con la prueba interna y enlaces](https://support.google.com/googleplay/android-developer/answer/9845334?hl=es)
- [Seguridad de los datos](https://support.google.com/googleplay/android-developer/answer/10787469?hl=es) y [eliminación de cuentas](https://support.google.com/googleplay/android-developer/answer/13327111?hl=es)
- [Compras de prueba y cuentas de licencia](https://developer.android.com/google/play/billing/test)
