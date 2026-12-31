# TODO — S.O.S-PY-FINAL-2027

## Tarea activa: eliminar escrituras automáticas de GitHub Actions
- [x] Crear rama `fix/secure-github-actions-workflows` desde `main`.
- [x] Cambiar validación Flutter a `contents: read` y checkout sin credenciales persistentes.
- [x] Eliminar publicación automática de `pubspec.lock`; exigir lockfile sincronizado con `flutter pub get --enforce-lockfile`.
- [x] Convertir importación ZIP a ejecución manual, solo lectura y artefacto de workflow; eliminar `git push origin HEAD:main`.
- [x] Revisión estática de seguridad: 10/10 aserciones PASS (permisos, credenciales, lockfile y ausencia de commit/push).
- [x] Abrir PR draft #11: https://github.com/jorgefepa1996/S.O.S-PY-FINAL-2027/pull/11
- [ ] CI remoto y parseo YAML/shell en runner: GitHub aún no muestra ejecuciones para el HEAD del PR.
- [ ] Cerrar la tarea cuando los workflows se ejecuten correctamente; no fusionar automáticamente.

## Siguiente bloque
- [ ] Integrar los cambios del bundle Claude sobre una rama basada en la historia remota actual, reconciliando divergencias con `main` y conservando el historial.
- [ ] Desarrollar iterativamente lo faltante por módulos, con pruebas por cada cambio.

