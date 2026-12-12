#!/usr/bin/env bash
set -euo pipefail

if [ "${1:-}" = --help ]; then
  echo 'En el Mac: bash tools/prepare_iphone_dev.sh [--no-open] o [--push-plist RUTA_ABSOLUTA]'
  echo 'Prepara Release con Supabase Dev. Por defecto abre Xcode para instalar en el iPhone.'
  echo 'Con --push-plist prepara Firebase Dev para archivar una beta interna de TestFlight.'
  exit 0
fi
if [ "$#" -gt 0 ] && ! { [ "$#" -eq 1 ] && [ "$1" = --no-open ]; } &&
  ! { [ "$#" -eq 2 ] && [ "$1" = --push-plist ] && [[ "$2" = /* ]]; }; then
  echo 'Usa --no-open o --push-plist con una ruta absoluta. Este flujo utiliza exclusivamente desarrollo.' >&2
  exit 64
fi
if [ "$(uname -s)" != Darwin ]; then
  echo 'Ejecuta este comando en el Mac con Xcode.' >&2
  exit 1
fi
for dependency in flutter dart git xcodebuild; do
  if ! command -v "$dependency" >/dev/null 2>&1; then
    echo "Falta $dependency en el PATH del Mac." >&2
    exit 1
  fi
done

# Fijar la app principal aunque se lance desde otra carpeta o desde el ensayo.
cd "$(dirname "$0")/.."

defines=(--dart-define=APP_ENV=development --dart-define=SUPABASE_URL=https://sxbxfjqgoddzhtcyhalw.supabase.co)
if [ "${1:-}" = --push-plist ]; then
  project=$(plutil -extract PROJECT_ID raw -o - "$2")
  bundle=$(plutil -extract BUNDLE_ID raw -o - "$2")
  app=$(plutil -extract GOOGLE_APP_ID raw -o - "$2")
  sender=$(plutil -extract GCM_SENDER_ID raw -o - "$2")
  api_key=$(plutil -extract API_KEY raw -o - "$2")
  if [ "$project" != entrenaop-dev ] || [ "$bundle" != com.entrenaOp.entrenaop ] ||
    [[ "$app" != 1:"$sender":ios:* ]] || [ -z "$sender" ] || [ -z "$api_key" ]; then
    echo 'El plist debe corresponder a EntrenaOP iOS en Firebase Dev.' >&2
    exit 64
  fi
  defines+=(--dart-define=PUSH_ENABLED=true
    "--dart-define=PUSH_FIREBASE_PROJECT_ID=$project"
    "--dart-define=PUSH_FIREBASE_SENDER_ID=$sender"
    "--dart-define=PUSH_FIREBASE_IOS_APP_ID=$app"
    "--dart-define=PUSH_FIREBASE_IOS_API_KEY=$api_key")
fi

xcodebuild -version
if ! flutter --version --machine | grep -Eq '"frameworkVersion"[[:space:]]*:[[:space:]]*"3\.47\.5"'; then
  echo 'Selecciona Flutter 3.47.5 antes de preparar la app.' >&2
  exit 1
fi
flutter pub get --enforce-lockfile

# Sobrescribe Generated.xcconfig: no heredar producción ni el JSON de compras.
# La firma interactiva queda en Xcode; no trasladar claves privadas al proyecto.
dart run tools/run_app.dart build ios --config-only --release --no-codesign --no-pub \
  "${defines[@]}"

if [ "${1:-}" = --push-plist ]; then
  echo 'Release Dev con push preparada para archivar desde el Mac.'
  echo 'Archiva Runner con ENTRENAOP_RELEASE_ENTITLEMENTS=Runner/RunnerTestFlightPush.entitlements.'
  exit 0
fi

cat <<'NEXT'
EntrenaOP Release Dev preparada. Todavía falta compilar e instalar desde Xcode.
1. Conecta y desbloquea el iPhone.
2. En Xcode selecciona el esquema «Runner iPhone» y tu iPhone físico.
3. Pulsa ▶︎ (Cmd+R). Si se solicita, permite a codesign usar el llavero.
Después podrás abrir EntrenaOP desde su icono y desconectar el cable.
Perfil → Versión de la app permite comprobar la revisión instalada.
Perfil → Conexión con Garmin → Conectar Garmin → Enviar una sesión.
Tras autorizar en Safari, vuelve a EntrenaOP y pulsa Actualizar estado si hace falta.
No hay que copiar credenciales ni archivos .env para Garmin.
NEXT
if [ "${1:-}" != --no-open ]; then
  open ios/Runner.xcworkspace
fi
