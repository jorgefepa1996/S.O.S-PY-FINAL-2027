# S.O.S-PY — cierre de redirecciones en comunicaciones HTTP policiales

## Alcance de la revisión (30/12/2026)
Base: integration/orionpy-unified-import (e5aee13910f0deefe8146edb6e73a4cff81a7334).
El cliente REST de operaciones y el envío existente de ubicación en segundo plano
utilizaban métodos HTTP de conveniencia sin desactivar explícitamente el seguimiento
de redirecciones. Se exige respuesta directa del origen autorizado, también si
la redirección apunta al mismo host. No se modifican contratos de API, permisos,
intervalos de ubicación, configuración institucional, ni autenticación Firebase.

## Implementación y plan de aceptación
- [x] Transporte HTTP compartido: solicitud explícita con followRedirects=false.
- [x] GET, POST y PATCH mantienen encabezados, JSON, timeout y control de identidad.
- [x] HTTP 3xx se trata como error; no hay confirmación de una operación ni
  reenvío deliberado a la URL indicada por el servidor.
- [x] El cliente temporal del envío de ubicación se cierra incluso en errores.
- [x] Casos unitarios de 301/302/303/307/308, destinos absolutos y relativos,
  y prueba de transporte HTTP real en loopback con dos servidores locales.
- [x] Inventario del scaffold y git diff --check aprobados localmente.
- [ ] GitHub Actions: flutter analyze, flutter test y APK debug de validación.
- [ ] Revisión y aprobación del propietario antes de integración.

## Bloqueos y límites
Flutter/Dart no están instalados en el entorno que preparó este PR. Los tests
nuevos están escritos, pero no se declaran aprobados hasta que CI los ejecute.
No se usan identidades reales, no se modifica la arquitectura y no se despliega.
El APK debug no equivale a validación de Firebase/FCM, GPS en dispositivos,
servidor institucional, iOS o integración operativa. El host final debe responder
directamente por HTTPS; cualquier redirección requiere corregir la configuración
del servidor. Esta nota específica evita sobrescribir PLAN/TODO/BLOQUEOS mientras
Jorge consolida las ramas de integración. Tras CI, incorporar el resultado en esos
archivos al revisar la integración.
