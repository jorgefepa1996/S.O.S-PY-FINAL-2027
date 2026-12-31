'use strict';

// Roles iniciales de S.O.S.PY. Ajustables mediante políticas institucionales aprobadas.
const ROLE_PERMISSIONS = Object.freeze({
  admin: Object.freeze(['*']),
  supervisor: Object.freeze([
    'emergency.view', 'emergency.timeline.view', 'emergency.resolve', 'emergency.cancel', 'emergency.assign', 'emergency.attend', 'emergency.units.manage',
    'dashboard.view', 'dashboard.analytics', 'dashboard.map', 'users.view', 'system.audit', 'notifications.manage', 'ai.assist.use'
  ]),
  operator: Object.freeze([
    'emergency.view', 'emergency.timeline.view', 'emergency.resolve', 'emergency.attend', 'emergency.assign', 'dashboard.view', 'dashboard.map', 'notifications.manage', 'ai.assist.use'
  ]),
  viewer: Object.freeze(['emergency.view', 'dashboard.view', 'dashboard.analytics', 'dashboard.map'])
});

const DASHBOARD_MESSAGE_PERMISSIONS = Object.freeze({
  request_initial_data: 'emergency.view',
  emergency_resolve: 'emergency.resolve',
  emergency_cancel: 'emergency.cancel',
  emergency_attend: 'emergency.attend',
  emergency_assign: 'emergency.assign',
  simulate_emergency: 'system.settings',
  emergency_comment: 'emergency.attend'
});

function roleHasPermission(role, permission) {
  const permissions = ROLE_PERMISSIONS[role] || [];
  return permissions.includes('*') || permissions.includes(permission);
}

module.exports = { ROLE_PERMISSIONS, DASHBOARD_MESSAGE_PERMISSIONS, roleHasPermission };
