# Reducción de vulnerabilidades — 30/12/2026

Base: integration/orionpy-unified-import, e5aee13910f0deefe8146edb6e73a4cff81a7334.

## Trabajo
- `npm audit --json` sobre el lockfile original: 52 hallazgos (1 crítico, 25 altos, 17 moderados, 9 bajos).
- `npm ci` del lockfile original en Node 24.24.0/npm 11.21.3 detectó dos dependencias opcionales faltantes. Se reconcilió con `npm install --package-lock-only --ignore-scripts --no-audit --no-fund`.
- `npm audit fix --package-lock-only --ignore-scripts`, sin --force, en copia aislada. No se cambió package.json ni el código del servidor/dashboard.
- Auditorías nuevas completa y --omit=dev: 47 hallazgos (1 crítico, 21 altos, 16 moderados, 9 bajos). Se eliminaron cinco entradas (bfj, gaxios, jsonpath, node-forge, underscore). No aparecieron entradas nuevas. El audit devuelve código 1 correctamente por los riesgos restantes.
- Cambios de resolución: bfj 7.1.0 → 7.0.2; gaxios 6.7.1 → 6.3.0 (resoluciones compatibles seleccionadas por npm audit fix, no upgrades forzados); node-forge 1.4.5 → 1.7.0; cuatro paquetes transitivos eliminados. Las actualizaciones se probaron antes de crear este PR.

## Validación ejecutada localmente
- [x] npm ci, Node 24.24.0/npm 11.21.3.
- [x] node tests/database_path.test.js (SQLite real y reapertura).
- [x] npm run test:dispatch-integration.
- [x] npm run test:dashboard-http.
- [x] npm run test:socket-auth.
- [x] npm run test:server-socket-e2e.
- [x] node tests/mobile_emergency_contract.test.js.
- [x] CI=true npm test -- --watchAll=false --runInBand (1 suite/1 test).
- [x] CI=true npm run build (compilación React de producción).
- [x] git diff --check; manifiesto sin cambios.
- [ ] Validación GitHub Actions y navegador Playwright en el PR.
- [ ] Revisar riesgos restantes y solucionar el crítico de la cadena sqlite3/tar por separado, con prueba de persistencia, migraciones, concurrencia y compatibilidad.

Este PR no certifica ausencia de vulnerabilidades ni preparación operativa. No se realizó despliegue ni se usaron datos institucionales. Esta nota separada evita colisiones con PLAN/TODO/BLOQUEOS; incorporar evidencia al consolidar.
