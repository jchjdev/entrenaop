# Web pública de EntrenaOP

## Revisión defensiva — 30/12/2026

La inspección de la web informativa, su empaquetado y los controles actuales
de Hostinger está registrada en la
[auditoría de seguridad](audits/security-2026-12-30.md). Javier ha activado
el MFA de Hostinger y se ha verificado su estado. Con su autorización se
han movido tres ZIP históricos y la carpeta de la antigua portada a
`/domains/entrenaop.es/web-releases/`, fuera de `public_html`, sin borrarlos.
Se han purgado la caché del alojamiento y el CDN del dominio público; las
cuatro URL exactas responden 404 con HEAD y GET desde un cliente sin caché.
Los archivos de publicación deben conservarse fuera de la raíz pública.
La portada y www sirven una CSP limitada a actualizar solicitudes inseguras.
Admin y Trainer sirven sus políticas propias, contrastadas con las plantillas
de ambos portales. La política pasó en Chrome local en once páginas, incluida
la privacidad antigua. La [primera fase propuesta](audits/security-2026-12-30.md#primera-fase-propuesta-para-la-web)
limita cinco cabeceras al dominio raíz y www. Se reserva HSTS para una
segunda decisión. La [comprobación en hPanel y el CDN](audits/security-2026-12-30.md#sexta-etapa)
confirma que el CDN está activo en los tres sitios. La portada referencia
cuatro CSS y tres JS con nombres estables. El CSS y el JS muestreados
permiten siete días de caché. Al cambiar su contenido conviene versionar
las URL y conservar la versión anterior para las páginas ya abiertas.
Queda por autorizar y verificar el cambio de cabeceras en el alojamiento.
También quedan pendientes la retención y DMARC.

## Logotipo de la portada · 29/12/2026

La [copia incremental 39acc00](audits/website-2026-12-29-logo.bundle)
requiere c2d7af1. La portada informativa usa el nombre con el lema original
sin corredor, a 242 píxeles en móvil y con el ancho habitual en escritorio.
Se comprobó la cabecera en un marco de 390 píxeles. La actualización parcial
requiere subir primero `assets/entrenaop-oposiciones.png` y luego el
`index.html` de la edición informativa. Conservar la imagen anterior para
el pie y las otras páginas.

Publicada el 29/12. Se cotejaron la raíz y `/index.html` con la edición
informativa. El alojamiento recomprimió el PNG sin diferencias de color
ni transparencia en los 968 × 188 píxeles. La copia de la app del deportista
está en `assets/branding/entrenaop_oposiciones.png`.

## Condiciones para la prueba · 29/12/2026

Con la copia web c2d7af1, `python tools/build_website_launch.py --condiciones-prueba`
genera cuatro archivos para la fase informativa. Subir solo `legal/index.html`,
`terms/index.html`, `terms/subscriptions.html` y `privacy/trainer.html`.
Conservar `privacy/index.html` y la política de la aplicación. La identificación
remite al contacto ya publicado. El anexo de Trainer es un modelo que las
partes deben concretar y formalizar. La edición comercial conserva sus
controles de identificación y de verificación del portal.

Publicadas las cuatro páginas informativas sin precios ni botones de compra.
El 29/12 se cotejaron las respuestas HTTP 200 con los cuatro archivos y se
comprobaron los destinos internos. La portada, la calculadora y la página
de preparadores siguen sin tarifas ni enlaces de compra. Antes de abrir
la contratación, revisar la identificación, las condiciones comerciales,
el procedimiento de desistimiento y los enlaces de navegación de la portada.

## Soporte · 29/12/2026

La [copia incremental c2d7af1](audits/website-2026-12-29-soporte.bundle)
requiere bb52f56. La página de soporte se incluye en el paquete informativo.
La edición parcial permite publicar solo soporte/index.html. El icono,
la portada y los estilos ya alojados coinciden con la edición local.
Se publicó únicamente [soporte](https://entrenaop.es/soporte/). La respuesta
HTTP 200 coincide con la copia local. Portada, privacidad de la app, baja,
estilos e icono respondieron correctamente. La ficha de Apple ya enlaza la página.

## Acceso a partir de los 18 años · 29/12/2026

La [copia incremental bb52f56](audits/website-2026-12-29-adultos.bundle)
requiere 8836e2f. Publicadas la portada sin enlace a Administración,
la calculadora con mínimo de 18, la página de preparadores y la
[política de la app](https://entrenaop.es/privacidad-app/). HTTP 200 y
contenido cotejado con el paquete, incluida la ruta /index.html.
La edición comercial completa sigue en preparación.

## Acceso privado y contacto · 29/12/2026

La [revisión 8836e2f](audits/website-2026-12-29-portada.bundle) requiere
2053ba6 y prescinde del enlace de Administración. El acceso directo
y sus controles de permisos se mantienen. En la política de privacidad
se mantienen el nombre y el correo corporativo existentes para Garmin.
No trasladar el domicilio del perfil de las tiendas a la web.

## Edición informativa para la prueba cerrada · 29/12/2026

Publicada en entrenaop.es con autorización de Javier. Se respaldó la portada
de 2602 bytes y se comprobó que la única coincidencia de rutas era index.html.
Los 39 archivos servidos respondieron correctamente. Las cuatro páginas
coinciden con el paquete. Tres PNG se recomprimieron sin diferencia de píxeles
y las dos variantes del logotipo pasaron de 2051 × 279 a 1600 × 218.
Portada, vídeo y enlaces de pie comprobados en Chrome. Sin cambios en
Admin, Trainer ni la política anterior de /privacy/.

`python tools/build_website_launch.py --politica-prueba` genera solo
`privacidad-app/index.html`. Comparte estilos y recursos con la edición
informativa. Enlaza la identificación ya publicada sin copiar los datos
del promotor. Comprobar la página pública antes de guardarla en Play.

La [copia incremental 2053ba6](audits/website-2026-12-29-adolescentes.bundle)
requiere b1806b1. Incluye las instrucciones de bloqueo y denuncia para
adolescentes. Se contrastaron los textos con los controles de la aplicación.

`python tools/build_website_launch.py --informativa` prepara portada, TGCF,
entrenadores y baja, con 87 referencias locales. La baja reutiliza los
pasos y plazos de la política en preparación y abre el portal de Trainer.
Esta edición no sustituye la política alojada ni incluye el aviso legal o
los textos de contratación provisionales. No acredita el cumplimiento legal.
Antes de subir, revisar la identificación visible en la política actual y en
los avisos del directorio y contacto. Respaldar la raíz de entrenaop.es.
Conservar /privacy/, las verificaciones y los subdominios. Probar sin sesión
las cuatro páginas, la política existente y el acceso al portal. Cuando se
publique la versión completa, conservar /baja/ o redirigirla a la sección
de eliminación de la nueva política.

## Conservación e identificación · 29/12/2026

La [copia incremental b1806b1](audits/website-2026-12-29-retencion.bundle)
requiere 99a4e70. El borrador explica el plazo de consulta del justificante
y distingue la conservación mercantil cuando proceda.

[Harbiz](https://www.harbiz.io/aviso-legal) y
[Trainingym](https://trainingym.com/en/aviso-legal) identifican a sus sociedades
en el aviso legal. [Calisteniapp](https://help.calisteniapp.com/es/docs/privacy)
incluye la sociedad y su dirección al final de la política. Se mantiene el
borrador sin datos personales del promotor. Sigue pendiente revisar la
identificación exigible para el sitio según el
[artículo 10 de la LSSI](https://www.boe.es/buscar/act.php?id=BOE-A-2002-13758#a10).

## Baja e historial compartido · 29/12/2026

La revisión local 99a4e70 explica el tratamiento de archivos privados,
historial de alumnos, justificantes y desconexión de Garmin en la sección
de baja. La [copia incremental](audits/website-2026-12-29-historial.bundle)
requiere 97e7bab. Se verificaron las ocho páginas, 181 referencias locales
y la integridad del ZIP de prueba. Sigue pendiente concretar los plazos
aplicables a los justificantes y la moderación antes de cerrar la declaración.
Ver [estado público y portal](STORE_PRIVACY_REVIEW.md). Sin despliegue.

## Contacto público · 29/12/2026

Usar ayuda@entrenaop.es y excluir domicilios particulares y datos personales
del borrador. La revisión local 97e7bab retira el contacto nominativo de
la copia anterior en dist. No modifica la web alojada. Antes de publicar
resolver la identificación legal y verificar una dirección profesional
válida para cada destino. No copiar datos del perfil de pagos a la web.
La [copia incremental](audits/website-2026-12-29-contacto.bundle) requiere 7eab3d8.

## Privacidad de la app y las compras · 29/12/2026

Borrador web `d4cb39a`. Amplía ubicación, carrera sin cobertura, Salud,
aceptaciones por tienda y procedimiento de desistimiento. Se conservan
los marcadores de identificación. Ocho páginas, 178 referencias locales y 43
archivos verificados. El dominio público sigue sin esta revisión. La
[copia incremental](audits/website-2026-12-29-privacidad.bundle) requiere
la revisión `bee3590` descrita debajo. Ver [comprobación de destino y tareas
para las tiendas](STORE_PRIVACY_REVIEW.md).

## Condiciones y privacidad profesional · 28/12/2026

La revisión web `bee3590` amplía `terms/subscriptions.html` para Pro y
Trainer. Desde las condiciones y la política general se accede a
`privacy/trainer.html`, con información para alumnos, instrucciones para
preparadores y un modelo de encargo con ficha individual. La aceptación
de prueba de las apps no cambia. Sin datos identificativos del titular
en las páginas ni publicación. Se comprobaron las ocho páginas, 176
referencias locales, los 43 archivos del ZIP y el rellenado con datos
ficticios en memoria. Para recuperar esta revisión basta la
[base](audits/website-2026-12-23-privacidad-producto.bundle) y la nueva
[copia incremental](audits/website-2026-12-28-trainer.bundle).

## Borrador de revisión · 28/12/2026

Las siete páginas de la revisión `5fdb280d` usan el buzón de ayuda y omiten
nombre y correo nominativo del titular. Quedan marcadores de identificación.
La política incluye Bunny, el portal de baja, la consulta del justificante
y el historial de terceros. Los precios de Trainer incluyen el IVA aplicable.
Verificadas 148 referencias locales y 42 archivos. Sin publicación web.
Para recuperar el repositorio, aplicar la [copia incremental](audits/website-2026-12-28-borrador.bundle)
sobre la [base del 23 de diciembre](audits/website-2026-12-23-privacidad-producto.bundle).

## Información de privacidad específica de EntrenaOP · 23/12/2026

Se amplía el borrador legal a partir de las prestaciones y los contratos
existentes: preparación adaptativa y baremos, relaciones profesionales,
directorio, Salud y Garmin, verificación especial y soporte. El aviso propio
de Connect IQ en Dev se conserva. La política incluye un enlace directo
a la solicitud de supresión por correo; la eliminación en la app está pendiente.
La identificación legal, los consentimientos y la información definitiva de
proveedores y conservación siguen pendientes de cierre. Esta revisión no
habilita funciones, cobros ni publicaciones. La copia recuperable actual es
[website-2026-12-23-privacidad-producto.bundle](audits/website-2026-12-23-privacidad-producto.bundle).

## Preparación legal e informativa · 23/12/2026

Javier pide preparar las condiciones legales y la web para subirla mientras
espera la respuesta de Apple. La revisión de `website/next` incorpora aviso
legal, privacidad, condiciones de uso y suscripciones accesibles desde las
tres páginas informativas. Se anuncia la futura descarga pública y apertura
de suscripciones. Para esta preparación se propone contactar por nuevas altas
de Trainer; sigue disponible el acceso para cuentas existentes y el directorio.

El paquete de revisión `build/entrenaop-web-borrador.zip` contiene 7 páginas
y 42 archivos. Se comprobaron 146 referencias locales, los tres casos del
motor TGCF, scripts y navegación de la portada a cada texto legal y a Trainer
en Chrome. El origen permanece en `website/next/`; la revisión `596a317` se conserva en la copia
[website-2026-12-23-lanzamiento-legal.bundle](audits/website-2026-12-23-lanzamiento-legal.bundle).

Antes de publicar, completar los datos reales del titular y revisar los textos.
`tools/build_website_launch.py` empaqueta la web incorporando los datos desde
un JSON local ignorado por Git, conforme al procedimiento de `website/next/README.md`.
El sitio publicado de Hostinger sigue pendiente. La aplicación y Trainer todavía
requieren revisión de sus condiciones definitivas y del circuito de aceptación
antes de la apertura comercial. [Preparación comercial](COMMERCIAL_LAUNCH_READINESS.md).

## Buscar preparador desde la portada

La maqueta local de Deportistas añade «Buscar preparador» junto a «Calculadora
TGCF». Abre el [directorio público](https://trainer.entrenaop.es/#/directory),
que muestra las fichas autorizadas para la web. El recorrido se comprobó en
Chrome y el enlace cabe también a 320 px. Queda en la revisión web `28ba028`,
disponible en la [copia completa](audits/website-2026-12-12-directorio.bundle).
La portada pública y la vista privada de Sites siguen en su revisión anterior.

## Primera web de lanzamiento

La entrega del 01/12/2026 reúne la portada de Deportistas, la Calculadora TGCF,
Entrenadores y la política de privacidad. Entrenadores presenta las funciones
del portal y enlaza su registro y su acceso desde la cabecera de la página y el
bloque de inicio. Se retiran la comparativa de precios, la contratación de
prueba y las preguntas ligadas a la oferta provisional. El alta profesional
se completa en Trainer.

La revisión se publicó en la [vista privada de EntrenaOP](https://entrenaop.javich.chatgpt.site)
de Sites, con acceso reservado a la cuenta propietaria de ChatGPT. Las
peticiones sin sesión a la portada, Entrenadores y su vídeo devolvieron 401.
La publicación en `entrenaop.es` queda pendiente de la revisión de Javier.

El commit web `4839c34` se conserva en la copia completa
[website-2026-12-01-lanzamiento.bundle](audits/website-2026-12-01-lanzamiento.bundle).
El ZIP local `build/entrenaop-web-2026-12-01.zip` contiene las cuatro páginas y
sus recursos. Se comprobaron 82 referencias locales, el cálculo de mínimos del
TGCF, el recorrido de navegación y los destinos de registro y acceso de Trainer
en el navegador. Los tres casos del motor web pasaron.

## Calculadora TGCF en la web

La maqueta de lanzamiento incorpora `website/next/tgcf.html`. La navegación
de Deportistas y Entrenadores ofrece acceso directo, y la portada enlaza a la
calculadora desde su bloque de herramientas. Javier elige presentar la utilidad
por su nombre, con un texto centrado en el cálculo. La página de Entrenadores
conserva el acceso al portal Trainer.

El visitante indica edad, columna H/M y marcas, o rellena objetivos de mínimos,
máximos y niveles A–D de Aire y Espacio. La suma y la nota sobre 10 son
orientativas. El cálculo usa el baremo local de referencia del anexo II de la
Orden DEF/15/2026, aplicable desde el 1 de enero de 2027. La web ejecuta el
mismo código Dart de puntuación que la app con la copia incluida del baremo.
Las marcas se procesan en memoria en el navegador. La página funciona sin
cuenta y usa la revisión fijada al compilar. La app conserva la autoría
versionada de ADMIN. [Contrato TGCF](PHYSICAL_ASSESSMENT_DOMAIN.md#puntuación-literal-del-tgcf).

Para actualizar el motor y el baremo estático con la versión del repositorio,
ejecutar `dart tools/build_website_tgcf.dart` y después
`node --test tools/test_website_tgcf.cjs` desde la raíz. La entrega del
30/11/2026 se conserva en `website/next/` para revisión local.

Se comprobó la navegación en el navegador y la calculadora a 320, 390 y
1440 px. Pasaron los tres casos del motor web, `flutter analyze` y 1.950
pruebas raíz, con una omisión existente. El ajuste de textos se comprobó en la
portada a las mismas anchuras y calculando los mínimos en TGCF. Los commits web
`1413b2d` y `cd1d864` se conservan en la copia completa
[website-2026-11-30-tgcf.bundle](audits/website-2026-11-30-tgcf.bundle).

## Movimiento en Trainer · WEB-012 · 31/10/2026

Javier confirma el lenguaje visual de WEB-011 y pide extenderlo a entrenadores
conservando los textos. El portal entra con perspectiva y se reúne con piezas
decorativas de alumnos, planificación y seguimiento. Esas piezas se recogen al
centrarse la vista y dejan libre la grabación real del portal. Los retratos
reutilizan los cuatro personajes ficticios del rodaje, no testimonios reales.

Una segunda escena conecta la agenda profesional con el móvil del deportista,
reutilizando pantallas reales de la demo. Se conservan los 60 párrafos y títulos;
precios, registro y preguntas frecuentes mantienen su HTML anterior íntegro.
No se añaden formularios ni llamadas a servicios, y las condiciones comerciales
siguen siendo las provisionales de WEB-007.

`trainer-motion.css` define las poses. El controlador compartido admite entrada
conservada: una vez visible, el vídeo no se retira mientras se consulta o se
alcanzan sus controles; al volver por encima, se deshace el montaje. El foco
mantiene la ventana estable. En móvil, el portal permanece estático y legible,
con movimiento en la relación agenda/app. Movimiento reducido o falta de JS
presentan la composición final sin las piezas decorativas del portal.

Comprobación: 320/390/768/1440 px sin desbordamiento; cuatro retratos cargados,
piezas retiradas a progreso 1, pausa de vídeo y foco estables. Tramo 100 con
directorio comprobado y devuelto a 5 sin extra. Portada del deportista revisada,
cinco scripts válidos y sin errores de consola observados. Evidencia en
`website/reviews/2026-10-31-trainer-motion/`. Commit web `98d58bf`, recuperable
con historial completo verificado en
`docs/audits/website-2026-10-31-trainer-motion.bundle`.

## Corrección del movimiento · WEB-011 · 31/10/2026

Javier aporta una grabación de Kotcha y descarta las tarjetas enormes de WEB-010.
Se refiere a objetos que entran desde posiciones separadas, cambian perspectiva
y se reúnen al desplazar la página, también al volver en sentido contrario.
Los tres textos de método recuperan sus columnas originales compactas, sin
capturas añadidas ni secciones fijadas. Se conservan los 51 párrafos y encabezados
actuales; el HTML completo del bloque Garmin/Apple Watch permanece intacto.

La escena de producto reúne el móvil con tres etiquetas decorativas. La escena
de disponibilidad reúne la pantalla real de la app, el icono propio y dos
ilustraciones de relojes. La portada acerca y desenfoca la pista mientras el
móvil gira, se reduce y sale al bajar; vuelve al invertir el desplazamiento.
No se cambia la foto, el vídeo ni los textos. La entrada inicial de texto/móvil
es breve y se desactiva junto a los demás efectos con movimiento reducido.
En móvil, texto y vídeo de portada mantienen su posición y visibilidad para que
el vídeo no desaparezca antes de que se alcance su fila; la pista y las dos
escenas de objetos conservan el tratamiento visual adaptado al ancho.

`assembly-motion.css` contiene las poses; `scroll-experience.js` interpola escala,
traslación, perspectiva, opacidad y desenfoque en una única tarea por fotograma.
No se intercepta el desplazamiento ni se introduce una librería. Sin JavaScript
se muestra la composición final. El diseño de dispositivos de WEB-010 sigue
vigente; su propuesta de tarjetas apiladas queda descartada por esta corrección.

Comprobado en el navegador: montaje reunido y parcialmente separado al volver,
salida de portada a 324 px y regreso a cero, tamaños 320/390/1440 sin desbordar,
vídeo móvil con opacidad completa y sin transformación de salida, sin errores
de consola. Cinco scripts con sintaxis correcta. Capturas y observaciones en
`website/reviews/2026-10-31-assembly/`. Commit web local `7186120`, con historial
completo verificado en `docs/audits/website-2026-10-31-assembly.bundle`.

## Fotografía, recorrido visual y relojes · WEB-010 · 31/10/2026

Javier confirma que los textos le gustan, añade contenido desde VS Code y pide
centrar la revisión en estilo. Se conservan sus 43 párrafos y encabezados previos,
incluido su añadido de Policía Nacional y objetivos generales en las preguntas.
La pista original generada vuelve al fondo de portada, junto al vídeo real.
Se reutiliza su imagen en WebP; no se toman fotografías ni recursos de Kotcha.

La referencia de Kotcha se revisa en navegador: utiliza imágenes de la app y el
reloj, secuencias al desplazarse y una explicación del recorrido de la sesión.
EntrenaOP adapta esa intención a tres tarjetas con sus textos ya existentes,
pantallas actuales y superposición nativa con `position: sticky`. El efecto se
desactiva con movimiento reducido o cuando la altura impide leer la tarjeta.
No se interceptan rueda, teclado o gestos y no se añaden dependencias.

El nuevo bloque de dispositivos muestra Garmin y Apple Watch con un recorrido
«sesión al reloj → entrenamiento → revisión». Describe sesiones y capacidades
compatibles; no promete compatibilidad universal ni añade otros fabricantes.
El acceso sigue INT-006/INT-023: Pro o servicio profesional vigente para conexión
y envío, sin Pro adicional al alumno con ese acceso; Salud conserva Free con
permiso. No se ofrece una asociación comercial con los fabricantes ni se cambia
el reparto de funciones. Las referencias responsables son
`DEVICE_INTEGRATIONS.md` y `DEVICE_APPLE_WATCH.md`.

Todo permanece en `website/next/` para revisión local. La web publicada no cambia.
Se revisan escritorio y móvil a 320/390/1440 px, la superposición en navegador
y la sintaxis de los cinco scripts; sin desbordamientos ni errores observados.
El commit independiente `9ccd2fe` queda incluido con todo su historial en
`docs/audits/website-2026-10-31-video-refresh.bundle`, verificado como completo.

## Portada con grabación real · WEB-008 · 31/10/2026

Javier descarta que la imagen anterior represente por sí sola la oferta actual
y elige una grabación real de EntrenaOP para el espacio visual de portada.
El 31/10 Javier autoriza preparar la demo y grabarla, manteniendo todo en local.
La imagen se sustituye en `website/next/` por una grabación de la interfaz real,
con datos ficticios. La web publicada y las aplicaciones publicadas no cambian.

### Resultado local · 31/10/2026

- Portada: `assets/athlete-demo.mp4`, H.264, 390 × 844, 20 fps, 34,75 segundos,
  sin audio. Inicio, semana, sesión activa con temporizador real, calculadoras
  FAS/ritmos, comparación de marcas y espacio del preparador.
- Página Trainer: `assets/trainer-demo.mp4`, H.264, 1440 × 900, 20 fps,
  32,75 segundos, sin audio. Agenda mensual/semanal con sesiones, cuatro alumnos
  con retratos generados, ficha, receta del circuito y gráfica de ritmo por serie.
- Los cuatro JPEG ficticios y sus prompts quedan en
  `tools/promo/assets/portraits/`. No representan clientes ni testimonios.
  Las recetas comparten datos estables entre mes, semana y detalle, e incluyen
  fases de carrera y resultados por tramo con el contrato real del editor.
- Los formatos se separan para conservar legibilidad en cada página. Hay
  pósteres WebP, pausa/reproducción, enlace al vídeo grande y rótulo de datos
  ficticios. Se intenta reproducción automática en bucle cuando el vídeo está
  visible; se respeta movimiento reducido y se pausa fuera de vista o al ocultar
  la pestaña. El navegador puede requerir que el usuario pulse reproducir.
- `tools/promo/` y `trainer_app/tool/promo/` contienen entradas de demo, datos y
  recorridos. Reutilizan widgets y Cubits existentes con repositorios en memoria.
  No inicializan Supabase, push ni compras; no crean cuentas, derechos o datos en
  Dev/producción. No modifican los `main.dart`, rutas o Cubits de producto.
- `tools/promo/record.ps1` reproduce los recorridos, captura los fotogramas
  reales del motor Flutter y los codifica con FFmpeg. No son pantallas dibujadas
  para el vídeo ni una sucesión de capturas históricas. Fuentes y limitaciones
  en `tools/promo/README.md`. PNG y manifiestos originales en `build/promo/`.
- Los builds navegables se sirven en `http://127.0.0.1:8780/` y
  `http://127.0.0.1:8781/` con `node tools/promo/serve.mjs`. Solo los recorridos
  preparados están conectados; las demás rutas muestran un aviso de demo.
  Cada proceso tiene datos locales: no se simula un backend compartido real.
- La maqueta se revisa con Live Server en `http://127.0.0.1:5500/`. Mantener
  abierta su ventana de VS Code. Las demos tienen servidor propio separado.

Comprobaciones: análisis de Flutter en raíz y Trainer sin incidencias, dos
recorridos de grabación correctos, script completo de exportación correcto,
compilaciones web de ambas demos y revisión de los vídeos en navegador con
vistas de 1440 y 390 px. Las dos páginas cargan los MP4 y sus dimensiones sin
errores; pausa/reproducción y pausa fuera de vista contrastadas. No equivale a
una prueba en un iPhone físico ni valida las funciones ajenas a la demo.
La revisión inicial está en `website/reviews/2026-10-31-video/`; la revisión
renovada está en `website/reviews/2026-10-31-refresh/`. También se comprueba la
portada a 320 px: tanto el título como los dos bloques gratuitos caben sin
desbordamiento horizontal. Los recorridos comprueban las cuatro fotos, la receta,
el desplazamiento hasta los resultados, las cuatro marcas FAS válidas y el
resultado de ritmo de ejemplo: 400 m a 4:10/km equivalen a 1:40.

La copia anterior `docs/audits/website-2026-10-31-video.bundle` conserva el commit
local `14f2faf`. El cierre de esta renovación añade una copia completa en
`docs/audits/website-2026-10-31-video-refresh.bundle`. No se añade un gitlink ni
un remoto al repositorio independiente.

### Calculadoras gratuitas visibles · WEB-009 · 31/10/2026

Javier pide dar protagonismo a las calculadoras FAS y de ritmos y explicar que
son gratuitas. Se contrasta el reparto Free vigente en `docs/PRODUCT.md`, el
dominio de evaluación física y las rutas reales de ambas pantallas. Esta
presentación no cambia los derechos comerciales ni las reglas de cálculo.

La portada enlaza desde el hero al bloque `#herramientas-gratis`. Dos tarjetas
explican la puntuación FAS y los ritmos/parciales, con capturas reales del rodaje
y la indicación «Gratis en la app». No requieren Pro; se indica que se usan en
EntrenaOP con una cuenta. No se presentan como calculadoras anónimas del HTML.

Los enlaces abren el vídeo en la escena correspondiente: FAS a 13,9 s y ritmos
a 19,8 s. `record.ps1` exporta `athlete-demo.chapters.json` y las capturas WebP;
`demo-video.js` toma esos tiempos para evitar enlaces desfasados al regrabar.
No se duplica el cálculo ni se crean servicios de identidad o contratación.

### Guion de demostración propuesto · 31/10/2026

Javier pide preparar alumnos y contenido ficticios para poder grabar la app.
Se propone una pieza de aproximadamente 25–30 segundos, sin sonido y en bucle,
con una indicación discreta de datos de demostración. No se atribuirán mejoras
deportivas, opiniones ni resultados comerciales a clientes reales.

| Personaje ficticio | Uso en la demostración |
| --- | --- |
| Lucía Vega | Deportista protagonista: semana con fuerza y carrera, sesión pendiente y resultados de ejemplo. |
| Dani Torres | Alumno que trabaja la carrera; aparece en el listado profesional y en su agenda. |
| Nora Martín | Alumna con trabajo de dominadas y una revisión técnica de ejemplo. |
| Marcos Vidal | Alumno centrado en mantener su condición física, con seguimiento reciente. |

El preparador se identifica como «Entrenador demo». No hacen falta correos,
teléfonos ni fotografías personales. Los nombres, estados y resultados son
material de demostración, no personas ni historiales de entrenamiento reales.

| Tiempo orientativo | Escena propuesta con pantallas existentes |
| --- | --- |
| 0–4 s | Inicio y preparación de Lucía. |
| 4–9 s | Mi plan y organización de su semana. |
| 9–14 s | Biblioteca y vista de una sesión guiada. |
| 14–19 s | Registro o consulta de resultados de ejemplo. |
| 19–25 s | Trainer: alumnos, agenda y seguimiento del mismo caso. |
| 25–30 s | Vuelta al espacio con el preparador en la app del deportista. |

Hay herramientas de capturas con widgets reales y repositorios ficticios en
`tools/athlete_navigation_visual_test.dart` y
`trainer_app/tool/capture_clients.dart`. Son base de trabajo; no constituyen
una grabación de navegación ni una app demo completa.

El guion anterior orienta el rodaje; el resultado se concreta en dos piezas
según la relación de pantallas del apartado «Resultado local». La demo utiliza
las fronteras de repositorio existentes. No se han necesitado altas en Dev ni
cambios en los Cubits, rutas de producción o reglas de negocio.

Para recorrer y revisar la maqueta se mantiene Live Server en
`http://127.0.0.1:5500/`. El servidor auxiliar `preview.mjs` utiliza el puerto
8765. El origen elegido debe permanecer abierto durante la revisión: cerrar
el servidor anterior dejaba sin servicio sus enlaces HTTP.

## App del deportista y oferta Trainer · WEB-007 · 31/10/2026

Javier pide renovar la maqueta tras la evolución de la app y la existencia del
portal profesional. La portada `website/next/index.html` presenta el recorrido
del deportista, incluyendo biblioteca, sesiones propias y trabajo con su
preparador. `website/next/trainers.html` explica por separado las herramientas y
la propuesta comercial para entrenadores. Ambas páginas comparten navegación
e identidad, sin construir un segundo panel.

El registro, acceso y contratación se enlazan con las rutas existentes:

- `https://trainer.entrenaop.es/#/register`.
- `https://trainer.entrenaop.es/#/login`.
- `https://trainer.entrenaop.es/#/subscription`.

Se contrasta el formulario público de registro y la redirección a login al
abrir contratación sin sesión. El guard de Trainer sigue resolviendo identidad,
estado de acceso y seguridad. No se añaden formularios de alta ni se envían
importes, capacidades o identificadores de producto desde la maqueta.

**Actualización de contratación autorizada · 02/11/2026:** el portal pasa al
catálogo gradual v3 de ensayo. La maqueta oculta debe adoptar un selector de
**5 a 100 alumnos, de uno en uno**, con accesos rápidos 5/10/20/35/50/75/100.
La tabla completa en céntimos está en
[trainer_pricing_sandbox_v3.json](commercial/trainer_pricing_sandbox_v3.json),
generada por `tools/trainer_pricing_catalog.py`. No interpolar precios con
otra fórmula ni mostrar solo cinco cupos. Separar herramientas comunes de
las diferencias entre niveles de
[TRAINER_PRICING_DRAFT.md](TRAINER_PRICING_DRAFT.md#prestaciones-objetivo-y-estado-real),
identificando Pro/directorio por plan y asistente como pendientes. Los enlaces
siguen apuntando al catálogo autorizado del portal, sin pasar precios ni cupos
como derechos desde la web. Este bloque prepara el contrato de actualización;
no acredita que se haya modificado o publicado la maqueta del otro chat.

**Estado anterior de la maqueta, pendiente de adaptar a v3:** la comparativa usa los importes provisionales de
[TRAINER_PRICING_DRAFT.md](TRAINER_PRICING_DRAFT.md): cinco tramos de 5/10/20/50/100
alumnos activos y tres niveles. Un selector cambia los tres importes; el extra
opcional de directorio suma 4,90 EUR/mes únicamente al Básico. Hay una tabla
completa que permite consultar los precios sin JavaScript.

La página identifica los precios y prestaciones como orientativos, pendientes
de cierre y en pruebas. Directorio incluido en Profesional/Completo; Pro personal
propuesto en Profesional y cobertura de alumnos activos propuesta en Completo.
No se ofrece algoritmo profesional ni almacenamiento ilimitado. Se explican
las exclusiones del cupo: «Para mí», alumnos inactivos/archivados e invitaciones
pendientes. El alumno no necesita Pro para recibir y ejecutar lo pautado.

Los enlaces de contratación abren el catálogo de ensayo vigente del portal,
que puede diferir de esta propuesta: no crean un Checkout desde la web pública.
No se modifica el catálogo ni el servidor, ni se activan cobros reales.
El rediseño sigue siendo local y conserva `website/dist/` y la web publicada.

### Comprobación · 31/10/2026

Portada de Trainer servida por HTTP local con respuesta 200. Sintaxis de los
tres scripts y 48 referencias/capturas locales correctas. Se prueban en navegador
los 15 precios base y los cinco totales con directorio opcional, conservando
los importes de Profesional/Completo; la tabla completa coincide.

Ambas páginas conservan el ancho disponible en viewports 320, 390, 768 y 1280.
El mayor tramo con extra también cabe a 320. Navegación entre espacios y nueva
vista del preparador del deportista comprobadas; sin errores de consola
observados. Capturas en `website/reviews/2026-10-31/`. El registro remoto se
inspecciona sin enviar datos y contratación sin sesión redirige al login.
No se crean usuarios, compras ni permisos para verificar esta maqueta.

## Enfoque acordado · WEB-004 · 16/10/2026

La web se diseña para presentar EntrenaOP cuando la aplicación esté preparada
para su lanzamiento. Su mensaje explica qué aporta el producto y a quién ayuda:
opositores, personal de las Fuerzas Armadas de Tierra, Armada, Aire y Espacio,
Guardia Civil y militares que preparan un ascenso.

Javier descarta organizar esta presentación según lo que está o no implementado
en cada programa. No será un catálogo de preparaciones ni una exposición del
roadmap. La descripción pública es general: preparación física vinculada al
objetivo, plan adaptado al contexto, entrenamiento semanal y seguimiento de
marcas y resultados. Este criterio editorial no cambia la cobertura del MVP,
las reglas deportivas ni el estado de implementación documentados en producto.

## Propuesta inicial · 16/10/2026

El borrador sigue en `website/next/`. HTML, CSS y JavaScript sin dependencias
ni servicios externos. La página puede abrirse como archivo o con
`node preview.mjs`, que sirve únicamente en `127.0.0.1:8765`.

Referencias solicitadas:

- [Calisteniapp](https://calisteniapp.com/es): protagonismo de la app y explicación
  visual de lo que aporta al entrenamiento.
- [Kotcha](https://www.kotcha.com/en): fotografía deportiva, jerarquía tipográfica
  y mensajes breves.

La composición mantiene el naranja y la identidad de EntrenaOP. La portada
utiliza una fotografía original generada con ImageGen. Las pantallas de la app
proceden de las revisiones visuales existentes del proyecto, con datos de ejemplo;
no se han dibujado funciones inexistentes ni añadido testimonios o estadísticas.
El selector de funciones cambia entre plan, semana y marcas. Las preguntas
frecuentes usan controles nativos de HTML.

Las entradas de entrenadores y administración solicitadas en WEB-003 quedaron
inicialmente desactivadas y marcadas como en construcción. WEB-007 sustituye
esos marcadores por la presentación Trainer y enlaces a los portales existentes.
La presencia de iOS y Android no incluye enlaces inventados a tiendas. La
política existente mantiene su contenido.

El alcance es local: `website/dist/` y el alojamiento no forman parte de este
rediseño. El guardado se realiza con commits locales y una copia del historial
independiente de `website/` en `docs/audits/`.

## Comprobación del borrador · 16/10/2026

- Vista HTTP local con respuesta 200; sintaxis de `site.js` y `preview.mjs`
  correcta.
- 23 referencias locales entre portada y privacidad comprobadas sin incidencias.
- Revisión de geometría a 320, 390, 768 y 1280 píxeles de viewport: contenido
  dentro del ancho disponible, descontando la barra de desplazamiento.
- Capturas de portada en móvil y escritorio y de producto en
  `website/reviews/2026-10-16/`.
- Selector de plan/semana/marcas comprobado, con una única opción activa y
  anuncio accesible; preguntas frecuentes y navegación a privacidad comprobadas.
- Sin errores de consola observados. Accesos profesionales desactivados.
- No se cambia la aplicación Flutter, el contenido legal ni la versión publicada.
