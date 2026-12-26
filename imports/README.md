# ORIÓN PY — importación integral desde paquete verificado

La rama `integration/orionpy-unified-import` está preparada para importar el paquete sin sobrescribir archivos existentes.

## Único paso manual
Subí el archivo `ORION_PY_IMPORT_PACKAGE_2026-12-26.zip` dentro de la carpeta `imports/` de esta rama. El workflow se dispara automáticamente, verifica el SHA-256, incorpora solo archivos nuevos, preserva colisiones y ejecuta validaciones antes de crear el commit.

SHA-256 esperado:
`3ee16f9f770ca376eb4bf2b997dea4e1e263e82ded62dc809b480c2b338caf0c`

No subas el paquete a `main`. No cambies el nombre del archivo. El workflow elimina el ZIP después de procesarlo y deja `IMPORTACION_INTEGRAL_RESULTADO.md` con el inventario importado y las colisiones preservadas.

El paquete excluye bases de datos, secretos, material de firma, reportes generados y plantillas antiguas de despliegue gratuito. Conserva las versiones actuales del repositorio para `database.js`, `database_path.js`, `police_workflow.js`, manifests, lockfile, test de rutas y app ciudadana.
