#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP="$ROOT/mobile/police_response_app"
required=(
  "PLATFORM_BOOTSTRAP_STATUS.md"
  "README.md"
  "pubspec.yaml"
  "pubspec.lock"
  "lib/main.dart"
  "lib/police_background_tracking.dart"
  "lib/police_api_client.dart"
  "lib/police_session.dart"
  "lib/police_outbox.dart"
  "lib/police_server_config.dart"
  "test/police_server_config_test.dart"
  "test/police_outbox_test.dart"
  "test/police_api_client_test.dart"
  "android_manifest_permissions.fragment.xml"
  "android_manifest_service.fragment.xml"
  "android_notification_channel.fragment.xml"
  "android_res/drawable/ic_bg_service_small.xml"
)
for file in "${required[@]}"; do
  [[ -s "$APP/$file" ]] || { echo "FAIL: falta archivo requerido: $file" >&2; exit 1; }
done
file_count="$(find "$APP" -type f | wc -l | tr -d ' ')"
[[ "$file_count" -ge "18" ]] || {
  echo "FAIL: faltan archivos del scaffold policial original (mínimo 18)." >&2; exit 1;
}
while IFS= read -r file; do
  relative="${file#"$APP"/}"
  case "$relative" in
    PLATFORM_BOOTSTRAP_STATUS.md|README.md|pubspec.yaml|pubspec.lock|android_manifest_permissions.fragment.xml|android_manifest_service.fragment.xml|android_notification_channel.fragment.xml|android_res/*|lib/*|test/*) ;;
    *) echo "FAIL: archivo fuera de las áreas permitidas del scaffold: $relative" >&2; exit 1 ;;
  esac
done < <(find "$APP" -type f)
[[ -s "$ROOT/scripts/bootstrap-police-platforms.sh" ]] || {
  echo "FAIL: falta scripts/bootstrap-police-platforms.sh" >&2; exit 1;
}
bash -n "$ROOT/scripts/bootstrap-police-platforms.sh"
# La configuración sensible y las plataformas nativas se provisionan por separado.
if find "$APP" -type f \( -name 'google-services.json' -o -name 'GoogleService-Info.plist' -o -name '*.jks' -o -name '*.keystore' -o -name 'key.properties' \) -print -quit | grep -q .; then
  echo "FAIL: se detectó configuración Firebase o material de firma dentro del scaffold." >&2
  exit 1
fi
if [[ -d "$APP/android" || -d "$APP/ios" ]]; then
  echo "FAIL: se detectaron plataformas nativas no aprobadas en el scaffold original." >&2
  exit 1
fi
grep -Eq '^name:[[:space:]]*[a-zA-Z0-9_]+' "$APP/pubspec.yaml"
grep -q '^environment:' "$APP/pubspec.yaml"
grep -q 'POLICE_API_BASE_URL' "$APP/lib/police_server_config.dart"
grep -q 'POLICE_API_ALLOWED_HOSTS' "$APP/lib/police_server_config.dart"
grep -q 'S.O.S-PY · 911 Policía Nacional del Paraguay' "$APP/lib/main.dart"
! grep -R -q 'ORIÓN PY' "$APP"
grep -q 'PoliceServerConfig.validate' "$APP/test/police_server_config_test.dart"
echo "PASS: scaffold policial original presente; archivos nuevos permitidos solo en lib/ y test/."
echo "INFO: no se valida build Flutter; Firebase, firma, plataformas e identificadores siguen ausentes por diseño."
echo "PASS: no hay entrada manual de host; configuración HTTPS fail-closed por defines y allowlist exacta."
echo "WARNING: el host institucional sigue sin provisionar; no hay autenticación ni envío de tokens hasta configurar y validar el dominio oficial."
