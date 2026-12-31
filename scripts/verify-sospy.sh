#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DASHBOARD="$ROOT_DIR/dashboard/emergency-dashboard-master"
POLICE_APP="$ROOT_DIR/mobile/police_response_app"
CITIZEN_APP="$ROOT_DIR/mobile/panic_button_flutter-master"

pass() { printf '\033[32mPASS\033[0m %s\n' "$1"; }
skip() { printf '\033[33mSKIP\033[0m %s\n' "$1"; }

cd "$DASHBOARD"
for file in server.js database.js authz.js api_route_auth.js ai_assistant_policy.js ai_audio_policy.js evidence_preview_token.js evidence_backup.js evidence_stream_upload.js ai_source_freshness.js ai_context_policy.js health_policy.js rate_limit.js mobile_auth.js location_quality.js police_workflow.js police_unit_recommendations.js police_realtime_policy.js mobile_message_queue.js; do
  node --check "$file"
done
pass "Sintaxis Node del backend"

for test in \
  tests/authz.test.js \
  tests/api_route_auth.test.js \
  tests/route_auth_matrix.test.js \
  tests/ai_assistant_policy.test.js \
  tests/ai_source_freshness.test.js \
  tests/ai_context_policy.test.js \
  tests/ai_audio_policy.test.js \
  tests/evidence_preview_token.test.js \
  tests/evidence_upload_policy.test.js \
  tests/evidence_stream_upload.test.js \
  tests/evidence_backup.test.js \
  tests/health_policy.test.js \
  tests/rate_limit.test.js \
  tests/police_workflow.test.js \
  tests/police_realtime_policy.test.js \
  tests/mobile_message_order.test.js \
  tests/police_unit_recommendations.test.js \
  tests/location_quality.test.js \
  tests/mobile_auth.test.js; do
  node "$test"
done
pass "Pruebas unitarias Node"

for test in \
  tests/police_schema_sqlite_test.py \
  tests/police_transactions_sqlite_test.py \
  tests/evidence_schema_sqlite_test.py \
  tests/ai_snapshot_sqlite_test.py \
  tests/backup_sqlite_test.py \
  tests/migration_backup_sqlite_test.py \
  tests/sqlite_integrity_test.py \
  tests/schema_migrations_sqlite_test.py \
  tests/system_integration_sqlite_test.py \
  tests/police_unit_location_join_sqlite_test.py \
  tests/evidence_limits_concurrency_sqlite_test.py; do
  python3 "$test"
done
pass "Pruebas SQLite aisladas e integración relacional"

if [ -x "$DASHBOARD/node_modules/.bin/tsc" ]; then
  (cd "$DASHBOARD" && ./node_modules/.bin/tsc --noEmit)
  pass "TypeScript"
else
  skip "TypeScript build: instalar dependencias del dashboard y ejecutar npm install"
fi

if command -v flutter >/dev/null 2>&1; then
  for app in "$CITIZEN_APP" "$POLICE_APP"; do
    if [ -f "$app/.dart_tool/package_config.json" ]; then
      (cd "$app" && flutter analyze)
      pass "Flutter analyze: $(basename "$app")"
    else
      skip "Flutter analyze: ejecutar flutter pub get en $(basename "$app")"
    fi
  done
else
  skip "Flutter analyze/build: Flutter SDK no está instalado en este entorno"
fi

printf '\nVerificación local terminada. Los PASS no sustituyen pruebas Firebase/OpenAI reales, pruebas en dispositivos ni certificación de producción.\n'
