# Candidato de migración y criterios de aceptación S.O.S PY FINAL

**Estado:** candidato aislado, no aprobado para producción. Base: PR #7
(aislamiento y confirmación durable de alertas); revisión humana obligatoria.

## Motor y evidencia

- libsql 0.5.29 sustituye sqlite3 5.1.7 y elimina tar del árbol bloqueado.
  El proyecto candidato requiere Node >=22; validar Node 22 y 24 en CI.
- Cada conexión tiene un worker. Las consultas, esperas de locks y cierres
  del motor síncrono no se ejecutan en el hilo principal del servidor.
  No se conecta a ningún servicio remoto de libsql.
- Pruebas locales con dependencias reales (Node 24.24.0): ocho suites pasan,
  incluidas persistencia, carga/recuperación de 120 alertas ficticias,
  compatibilidad de archivo SQLite externo, BLOB, contención, fallo de worker,
  despacho, HTTP, autenticación Socket.IO, E2E de servidor y contrato móvil.
  Son ensayos de laboratorio, no una evaluación de capacidad de producción.
- La CI candidata valida los informes completos y de producción y falla
  si hay vulnerabilidades críticas o tar. Un resultado de cero críticas
  no equivale a cero vulnerabilidades ni a aprobación de seguridad.

## Ensayo de migración y reversión (no ejecutar sobre operación real sin autorización)

1. Registrar versión, plataforma, arquitectura, tamaño, cifrado y política
   de almacenamiento del servidor autorizado. Usar una copia desidentificada
   en un entorno aislado bajo control institucional.
2. Detener escrituras en el entorno de ensayo; obtener snapshot consistente
   con SQLite backup o cierre/checkpoint verificado. No copiar solo el
   archivo principal si hay WAL pendiente. Conservar original, binarios,
   lockfile y configuración bajo acceso y custodia controlados.
3. Con el motor anterior, comprobar integrity_check, foreign_key_check,
   recuentos y estados de registros y alertas abiertas. Guardar evidencia
   sin divulgar datos personales.
4. Instalar exactamente el lockfile candidato y repetir dichas comprobaciones
   en una copia separada. Ejecutar todas las suites, simular reinicio y corte
   de procesos, medir latencias p95/p99, memoria, fallos, profundidad de cola,
   backlog e idempotencia bajo carga acordada; comprobar que el servidor
   no emite ACK de recepción si no hubo commit. No usar emergencias reales.
5. Ensayar recuperación desde copia con el binario anterior y validar
   reconciliación de alertas posteriores. No restaurar a ciegas un snapshot
   sobre escrituras nuevas: requiere procedimiento de reconciliación aprobado.
6. Firmar resultados, responsables, criterios de pausa y plan de rollback;
   sin aprobación no integrar ni desplegar.

## Siete puertas verificables

| Bloque | Evidencia existente | Criterio pendiente para cerrar |
|---|---|---|
| 1. Persistencia y recuperación | PR #7; ensayo de worker y 120 SOS ficticios | Prueba de estrés prolongada, recuperación de fallos de proceso/disco y restauración en infraestructura objetivo; cero ACK sin registro durable |
| 2. Seguridad | PR #5 y candidato libsql; auditorías CI | Resolver/aceptar formalmente hallazgos restantes según exposición; revisar dependencias, secretos, permisos y configuración del entorno; evaluación independiente |
| 3. Integración | Pruebas de servidor, Socket.IO, despacho, contrato y navegador en CI previa | Recorrido completo con builds ciudadano/policía/dashboard de un mismo commit, datos ficticios, ACK, reintento, reconexión y cierre de incidente |
| 4. Dispositivos reales | Aún no validado aquí | Matriz Android y iOS según alcance, permisos, batería, bloqueo, pérdida y cambio de red, recuperación y accesibilidad; pruebas en hardware y redes autorizados |
| 5. Asistencia IA | Alcance a validar | Ayuda al operador: resumen de reportes voluntarios, clasificación sugerida, verificación humana, respuesta a fallos, auditoría y acceso mínimo; no tomar decisiones coercitivas automáticas ni activar sensores encubiertos |
| 6. Auditoría de liberación | CI y evidencia de regresión | Revisor independiente, pruebas de carga y recuperación, pruebas de privacidad y seguridad, trazabilidad de evidencia a commit, corrección y repetición de fallos |
| 7. Entrega institucional | Este procedimiento preliminar | Manuales, inventario, licencias, SBOM, builds firmados, SLA/soporte acordado, transferencia segura, aceptación institucional y autorización de red con operadores para acceso de datos sin cargo (si procede) |

La aprobación de los siete puntos requiere evidencia reproducible, responsables
y conformidad explícita. No calibrar un porcentaje global de salud sin criterios
acordados. No incluir datos reales, credenciales o respaldos privados en GitHub.
No distribuir código privado, publicar una release ni operar infraestructura real
antes de la autorización correspondiente.
