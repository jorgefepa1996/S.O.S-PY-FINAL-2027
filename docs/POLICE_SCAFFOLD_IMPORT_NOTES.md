# Importación del scaffold policial — actualización documental

Fecha: 2026-12-22

## Texto para PLAN.md

Agregar en `Estado verificado`:
- [x] Paquete manual del scaffold policial preparado desde el ZIP maestro, con 10 archivos fuente originales, bootstrap original, validador y workflow CI; rutas alineadas con la raíz del repositorio.
- [ ] Importación remota pendiente hasta cargar y confirmar este paquete en `main`.
- [ ] Ejecutar y comprobar `Police scaffold validation` después de la carga.

Reemplazar la sección `Próxima tarea atómica` por:
> Cargar el paquete policial en la raíz del repositorio, verificar el workflow `Police scaffold validation` y registrar el commit resultante. Después, resolver el host HTTPS institucional y el aislamiento UID/servidor antes de pruebas con cuentas reales.

Añadir en `Hallazgos y decisiones`:
- El paquete manual conserva los 10 archivos originales sin generar `android/`, `ios/`, Firebase ni credenciales.
- `scripts/verify-police-scaffold.sh` valida inventario, `pubspec.yaml`, ausencia de secretos/plataformas nativas y sintaxis del bootstrap. No equivale a `flutter analyze`, build ni prueba funcional.
- El bootstrap original conserva `--org py.sospy` y `sospy_police_response`; no ejecutarlo hasta confirmar los identificadores institucionales.

## Texto para BLOQUEOS.md

Agregar una sección `## App policial — importación manual preparada`:
- Paquete construido desde `DOC-20261220-WA0021.zip` (SHA-256 maestro `e494314b13767517561d65090e03a114146a8fc09c69e2b0c1243f1cbbb86dfc`).
- Incluye los 10 archivos originales, `scripts/bootstrap-police-platforms.sh`, `scripts/verify-police-scaffold.sh` y `.github/workflows/police-scaffold-validation.yml`.
- La importación a GitHub sigue pendiente hasta verificar los archivos en `main` y el resultado del workflow.
- Bloqueo crítico sin resolver: `lib/main.dart` permite definir un host HTTPS arbitrario y enviarle el Firebase ID token como Bearer. No usar cuentas reales ni desplegar hasta restringir el destino a un host institucional permitido, provisionado y verificable.
- No ejecutar el bootstrap hasta aprobar `py.sospy` y `sospy_police_response`; no crear IDs, plataformas, Firebase ni credenciales ficticias.


## Endurecimiento del servidor — actualización 2026-12-23

- El paquete incorpora `lib/police_server_config.dart` y pruebas unitarias para configuración fail-closed del host.
- `PoliceLogin` ya no permite escribir un servidor. Requiere `POLICE_API_BASE_URL` y `POLICE_API_ALLOWED_HOSTS` provisionados en el build; sin ellos el acceso queda deshabilitado antes de Firebase Authentication.
- REST, Socket.IO y seguimiento de fondo reciben el origen ya validado; el isolate vuelve a validar el host.
- Se actualizó el verificador de inventario y el workflow para ejecutar `flutter pub get` y `flutter test`.
- El host oficial sigue siendo un dato institucional pendiente. No se inventó ni se configuró un dominio de ejemplo; no usar cuentas reales ni activar despliegue hasta obtenerlo y aprobar el pipeline de release.
- El ZIP endurecido no genera plataformas nativas ni resuelve identificadores Android/iOS institucionales.
