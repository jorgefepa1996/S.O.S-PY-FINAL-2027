# Fase 6 — Paso 7: móviles policiales y asignaciones

## Objetivo
Incorporar un registro institucional de móviles y vincular cada asignación con el expediente de emergencia, manteniendo el historial de la respuesta.

## Implementado
- Tablas SQLite `police_units` y `emergency_unit_assignments`, creadas de forma idempotente.
- Registro de móvil con código institucional y dependencia.
- Estados admitidos del móvil: `available`, `assigned`, `en_route`, `on_scene`, `out_of_service`.
- Asignación de un móvil a un expediente existente, con funcionario autenticado como responsable.
- Consulta de asignaciones por expediente.
- Cambios de estado registran eventos en `emergency_events`: asignación, en camino, en el lugar, disponibilidad y fuera de servicio.
- Cierre de asignación cuando el móvil vuelve a disponible o queda fuera de servicio.
- Auditoría institucional de alta, asignación y cambio de estado.
- La API de móviles y asignaciones exige sesión válida y permisos del servidor.
- La cronología no expone el identificador interno del funcionario.

## Permisos iniciales
- Administrador: todos los permisos.
- Supervisor: administrar móviles y asignar unidades.
- Operador: asignar unidades y cambiar estados.
- Visualizador: consulta general permitida, sin administrar ni asignar móviles.

La matriz es inicial y debe ser aprobada por la institución antes de producción.

## Rutas incorporadas
- `GET /api/police-units`
- `POST /api/police-units`
- `POST /api/emergencies/:id/assign-unit`
- `PATCH /api/police-units/:id/status`
- `GET /api/emergencies/:id/units`

Todas las rutas de escritura requieren autenticación institucional y autorización por rol. Los identificadores y estados se validan en servidor.

## Límites conocidos
- Esta etapa registra unidades y estados, pero **no implementa todavía una aplicación policial móvil ni seguimiento GPS automático de patrulleros**.
- No hay integración con sistemas reales de la Policía Nacional, CAD/911, radios, AVL ni cámaras vehiculares.
- No se ejecutaron pruebas de extremo a extremo con usuarios institucionales reales.
- No se compiló React ni se probó el API con el módulo SQLite real en esta sesión porque las dependencias no están instaladas.
- La asignación es una primera versión de registro; para operación real se requiere transacción atómica, control de concurrencia y reglas de asignación/retorno aprobadas por la institución.

## Próxima etapa recomendada
Construir la aplicación policial y su autenticación institucional; vincular cada móvil a agentes autorizados, telemetría GPS con permisos, confirmación de recepción y cambios de estado desde el dispositivo, y sincronización resiliente con el centro de monitoreo.
