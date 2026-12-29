# Portal de eliminación de cuentas de EntrenaOP

## Alcance

La ruta `https://trainer.entrenaop.es/#/account-deletion` pertenece al panel
Trainer completo. El navegador resuelve lo que sigue a `#`. Una respuesta
correcta de la portada no demuestra que funcionen la solicitud y el
justificante. La cuenta y la app que solicitan la baja deben utilizar el
mismo proyecto que el portal.

El 29/12/2026 se comprobó que la dirección publicada seguía en desarrollo.
El empaquetado local no cambia el dominio ni el servidor. No hay un
despliegue de producción en estas herramientas.

## Comprobaciones locales

Desde la raíz, con Python 3 y las dependencias de Flutter disponibles:

```powershell
python -m unittest tools.test_website_privacy
python tools/build_website_launch.py --output build/website-portal-test-29.zip
python tools/build_trainer_portal.py --help
python tools/build_website_launch.py --help
```

Los ZIP se crean sin sobrescribir. Escoge otro nombre al repetir. En el
ensayo pasaron seis pruebas, ocho páginas y 181 referencias locales.
Para comprobar la compilación real se ejecutó desde `trainer_app/`:

```powershell
flutter build web --release --no-pub --csp --no-web-resources-cdn --no-source-maps --no-wasm-dry-run --output=build/portal-verify-local-29 --dart-define=APP_ENV=production --dart-define=SUPABASE_URL=https://xxxxxxxxxxxxxxxxxxxx.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_invalid_local_fixture_not_a_real_key
```

Ese proyecto y esa clave son ficticios. El ensayo local de empaquetado
produjo 40 archivos y se contrastó el contenido servido simulado con
el ZIP. No distribuirlo. No se verificaron autenticación ni operaciones
remotas de producción.

## Antes de cambiar el destino

1. Aislar el alojamiento de pruebas. El flujo `.github/workflows/trainer-dev.yml`
   puede publicar en el mismo dominio si `TRAINER_DEV_DEPLOY_ENABLED` está
   activo. Separar también las credenciales de transferencia y comprobar
   los enlaces de baja y acceso de los clientes Dev existentes. Evitar que
   la versión Android de prueba envíe a un usuario al entorno equivocado.
2. Verificar el proyecto de producción, sus migraciones, autenticación,
   archivos, funciones, permisos, proveedores, automatización, alertas y
   política de conservación según [el procedimiento de baja](ACCOUNT_DELETION.md).
   No reutilizar horarios ni credenciales Dev en producción.
3. En una copia limpia de la revisión aprobada, con dependencias resueltas,
   definir `TRAINER_PRODUCTION_PROJECT` y `TRAINER_PRODUCTION_PUBLISHABLE_KEY`
   con el identificador real y la clave **pública** del mismo proyecto.
   Nunca usar una clave administrativa. El control local detecta Dev,
   pero la pertenencia de la clave se debe comprobar en el entorno destino.
4. Antes de ejecutar la publicación autorizada, revisar el contenido de
   Trainer y disponer de un procedimiento de reversión. El ZIP de producción
   está preparado para la raíz del host profesional y contiene sus propias
   reglas de conexiones. No usar el publicador ni el ZIP de Dev.

## Secuencia de entrega pendiente

Desde la raíz, con la configuración anterior, generar el ZIP de Trainer.
Esta orden compila y guarda el paquete, sin publicarlo.

```powershell
python tools/build_trainer_portal.py --output build/trainer-prod.zip
```

Tras el despliegue autorizado, comprobar que el manifiesto y los archivos
servidos coinciden con el paquete local. Con el destino en Dev la verificación
debe fallar. La web informativa final ejecuta la misma comprobación.

```powershell
python tools/build_website_launch.py --check-portal --portal-archive build/trainer-prod.zip
```

Abrir la ruta sin sesión y con sesión. Usar cuentas sintéticas exclusivas,
validar la solicitud, cierre de sesión, referencia y consulta hasta que
termine el procesamiento. Comprobar la retirada del acceso y que el historial
del alumno vinculado permanece intacto. Validar la ruta desde la app de
distribución. No entregar a la tienda una URL que no haya pasado este recorrido.

Solo después de la validación y la revisión legal, preparar la web con el
archivo privado de identificación fuera del repositorio. La herramienta
solo descarga los archivos del portal y no le transmite ese archivo.

```powershell
python tools/build_website_launch.py --details $env:ENTRENAOP_WEB_DETAILS --portal-archive build/trainer-prod.zip --output build/website-prod.zip
```

Después de publicar la web, verificar en un navegador sin sesión la dirección
`https://entrenaop.es/privacy/#eliminar-cuenta`, las instrucciones y el enlace
al portal antes de facilitar la URL a Google Play.
