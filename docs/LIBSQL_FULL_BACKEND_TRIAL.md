# Experimento aislado: eliminación del riesgo crítico de la cadena SQLite

Se amplía la prueba previa de Jorge (rama test/libsql-backend-contract) a la
versión completa del servidor. No se cambia el driver, manifiesto, lockfile ni
arranque de producción en esta rama. El workflow genera el manifiesto candidato
solo en la máquina temporal de CI y prueba el servidor real con datos sintéticos.

## Evidencia local
- Auditoría de la propuesta #5: 47 hallazgos, 1 crítico, 21 altos.
- Candidato local: reemplazar sqlite3 por libsql@0.5.29 en un manifiesto temporal,
  generar lockfile y auditar: 42 hallazgos, 0 críticos, 17 altos, 16 moderados, 9
  bajos; no sqlite3 ni tar en el lockfile candidato. No es la auditoría de la
  dependencia activa en producción.
- Con el adaptador previo de prueba, pasaron localmente la suite SQLite, despacho
  persistente, HTTP Dashboard y E2E Socket.IO del servidor completo.
- Se ajustó el código primario SQLITE_CONSTRAINT para conservar el comportamiento
  que espera la aplicación ante restricciones de unicidad. La prueba de
  lastID/changes, error de restricción y conservación del dato pasó con ambos
  motores reales localmente.
- Se ejecutó nuevamente el adaptador ajustado: suite SQLite, despacho persistente,
  HTTP Dashboard, autenticación Socket.IO, E2E de red y contrato SOS ciudadano
  aprobaron localmente. La matriz CI Node 22/24 sigue pendiente.

## Límites de seguridad
El adaptador sigue siendo exclusivamente de prueba y usa API síncrona. No se
debe promover a producción sin evaluación del bloqueo del event loop, concurrencia
y carga, compatibilidad con bases existentes y copias de recuperación, revisión de
códigos de error y pruebas de dispositivo/integración. No ejecutar con bases reales.
La propuesta permite decidir el diseño final sin forzar tar fuera del contrato de
dependencias. No elimina por sí misma la vulnerabilidad crítica del lockfile activo.
