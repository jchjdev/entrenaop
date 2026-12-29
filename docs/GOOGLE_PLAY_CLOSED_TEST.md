# EntrenaOP · Prueba cerrada de Android

## Estado en Play Console · 29/12/2026

Esperar a que estén listos los vídeos antes de enviar a revisión o invitar.
El panel inicial indicaba 1 de 12 tareas de configuración completadas,
0 participantes y versión anterior 126 en la lista de últimas subidas.
En Alpha había un borrador de la 57. España se ha guardado como único
territorio. No se han importado listas ni activado la prueba.

## Antes de invitar

1. Abrir [Play Console](https://play.google.com/console/) con la cuenta de desarrollador existente. Seleccionar EntrenaOP y revisar el panel, las verificaciones de cuenta y el código más alto de todos los canales, incluidos borradores. Identificador de la app `com.entrenaOp.entrenaop`. No crear otra cuenta de desarrollador.
2. Completar las tareas que muestre el panel. Revisar ficha, contacto, categoría, anuncios, clasificación, edades, declaraciones de salud, funciones financieras y relación con organismos públicos. Revisar también el estado de comerciante y los avisos bancarios. No dar por resueltas las advertencias históricas ni suponer que todas bloquean la prueba.
3. Contrastar [el inventario de datos](STORE_PRIVACY_REVIEW.md) con la versión que se va a probar. Completar Seguridad de los datos. Desde un navegador sin sesión, comprobar política pública, condiciones y que la baja funciona contra el mismo entorno que la app. Abrir también los enlaces desde Android. La portada comercial puede esperar. Evitar datos personales reales de entrenamiento en desarrollo y revisar que las cuentas estén aisladas.
4. En Acceso a la aplicación facilitar a Google una cuenta exclusiva de revisión con datos ficticios que funcione durante toda la revisión, instrucciones y acceso a funciones restringidas sin compras ni intervención manual. Guardar credenciales solo en el campo privado de la consola. Probar desde una instalación limpia.
5. En Pruebas y lanzamiento → Prueba cerrada, gestionar un canal para España si todos tienen cuenta de Play española. Ajustar países según el grupo. Configurar el canal de comentarios y una lista privada de cuentas de Google de Play Store. Añadir 15–18 si es posible, guardar y seleccionar la lista. No guardar correos en Git ni repartir la lista entre participantes.
6. Crear versión en ese canal con el paquete firmado y código libre superior al anterior. Revisar avisos, permisos, compatibilidad, informe previo al lanzamiento y resumen de publicación. Enviar los cambios de prueba a revisión cuando estén verificados. Comprobar si la publicación gestionada exige publicar los cambios aprobados. No promover a producción.
7. Cuando esté disponible, copiar el enlace de participación de la pestaña Testers del canal cerrado. Validar primero con una cuenta elegible que pertenezca a la lista, instalar desde Play y contrastar la versión en el móvil. Compartir el enlace y [el texto breve](PRUEBA_ANDROID.txt) por privado. Si falla, revisar cuenta de Play, lista, país, disponibilidad, canal interno y dispositivo compatible antes de desinstalar o perder datos locales.

## Candidata local · 29/12/2026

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
