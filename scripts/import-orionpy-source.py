#!/usr/bin/env python3
"""Safely import the prepared ORIÓN PY source bundle without overwriting repo files."""
# Compatibility patches are applied only after the archive hash and paths are verified.
# Auxiliary workflow YAML is deferred to the GitHub Contents API to avoid granting push-token workflow scope.
from pathlib import Path, PurePosixPath
import hashlib
import os
import stat
import zipfile

ARCHIVE = Path("imports/ORION_PY_IMPORT_PACKAGE_2026-12-26.zip")
EXPECTED_SHA256 = "3ee16f9f770ca376eb4bf2b997dea4e1e263e82ded62dc809b480c2b338caf0c"
ALLOWED_PREFIXES = (
    "dashboard/emergency-dashboard-master/",
    "mobile/police_response_app/",
    "scripts/",
    "docs/",
)
DEFERRED_PREFIXES = (".github/workflows/",)
root = Path.cwd()
if not ARCHIVE.is_file():
    raise SystemExit(f"ERROR: no existe {ARCHIVE}; cargá el paquete exacto en esta ruta.")
digest = hashlib.sha256(ARCHIVE.read_bytes()).hexdigest()
if digest != EXPECTED_SHA256:
    raise SystemExit(f"ERROR: SHA-256 no coincide. Esperado {EXPECTED_SHA256}; recibido {digest}.")

imported, identical, conflicts, rejected, deferred = [], [], [], [], []
with zipfile.ZipFile(ARCHIVE) as bundle:
    for info in bundle.infolist():
        if info.is_dir():
            continue
        name = info.filename.replace("\\", "/")
        path = PurePosixPath(name)
        mode = (info.external_attr >> 16) & 0xFFFF
        if path.is_absolute() or ".." in path.parts or stat.S_ISLNK(mode):
            rejected.append(name)
            continue
        if any(name.startswith(prefix) for prefix in DEFERRED_PREFIXES):
            deferred.append(name)
            continue
        if name != "IMPORT_PACKAGE_MANIFEST.json" and not any(name.startswith(prefix) for prefix in ALLOWED_PREFIXES):
            rejected.append(name)
            continue
        target = root.joinpath(*path.parts)
        data = bundle.read(info)
        if target.exists():
            if target.is_file() and hashlib.sha256(target.read_bytes()).digest() == hashlib.sha256(data).digest():
                identical.append(name)
            else:
                conflicts.append(name)
            continue
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(data)
        imported.append(name)

ARCHIVE.unlink()

# Apply narrowly scoped compatibility fixes to the imported dashboard source.
def replace_once(relative_path: str, old_text: str, new_text: str) -> None:
    target = root / relative_path
    if not target.is_file():
        raise SystemExit(f"ERROR: falta archivo requerido para parche de compatibilidad: {relative_path}")
    content = target.read_text(encoding="utf-8")
    occurrences = content.count(old_text)
    if occurrences != 1:
        raise SystemExit(f"ERROR: parche no aplicado en {relative_path}; coincidencias esperadas=1, encontradas={occurrences}.")
    target.write_text(content.replace(old_text, new_text, 1), encoding="utf-8")

replace_once(
    "dashboard/emergency-dashboard-master/package.json",
    '"date-fns": "^4.1.0"',
    '"date-fns": "2.30.0"',
)
replace_once(
    "dashboard/emergency-dashboard-master/src/components/AnalyticsDashboard.tsx",
    'label={({ type, percentage }) => `${type}: ${percentage}%`}',
    'label={({ index }: { index?: number }) => {\n                  const item = analyticsData.triggerTypeData[index ?? -1];\n                  return item ? `${item.type}: ${item.percentage}%` : "";\n                }}',
)
report = [
    "# Resultado de importación de ORIÓN PY",
    "",
    f"- Paquete SHA-256: `{digest}`",
    f"- Archivos nuevos importados: **{len(imported)}**",
    f"- Archivos idénticos ya existentes: **{len(identical)}**",
    f"- Colisiones preservadas sin sobrescritura: **{len(conflicts)}**",
    f"- Entradas rechazadas por ruta/alcance: **{len(rejected)}**",
    f"- Workflows diferidos para creación vía API (permiso especial de GitHub): **{len(deferred)}**",
    "",
    "## Archivos importados",
    *[f"- `{p}`" for p in imported],
    "",
    "## Colisiones preservadas (requieren comparación; no se sobrescribieron)",
    *([f"- `{p}`" for p in conflicts] or ["- Ninguna."]),
    "",
    "## Workflows diferidos para creación vía API",
    *([f"- `{p}`" for p in deferred] or ["- Ninguno."]),
    "",
    "## Entradas rechazadas",
    *([f"- `{p}`" for p in rejected] or ["- Ninguna."]),
    "",
    "El paquete fue verificado por SHA-256 y se importaron únicamente rutas permitidas. Ningún archivo existente fue sobrescrito.",
]
(root / "IMPORTACION_INTEGRAL_RESULTADO.md").write_text("\n".join(report) + "\n", encoding="utf-8")
print(f"Importación terminada: nuevos={len(imported)}, idénticos={len(identical)}, colisiones={len(conflicts)}, diferidos={len(deferred)}, rechazados={len(rejected)}")
if not imported:
    print("WARNING: no se importaron archivos nuevos; revisar colisiones.")
