'use strict';

const UNIT_ID = /^unit_[A-Za-z0-9-]{20,50}$/;
const ASSIGNMENT_ID = /^asg_[A-Za-z0-9-]{20,50}$/;
const EMERGENCY_ID = /^[A-Za-z0-9_-]{1,128}$/;
const UNIT_STATUSES = new Set(['available', 'assigned', 'en_route', 'on_scene', 'out_of_service']);
const ASSIGNMENT_STATUSES = new Set(['assigned', 'en_route', 'on_scene', 'completed', 'cancelled']);

/**
 * Socket events are deliberately small invalidation signals. Never place citizen
 * profile fields, contact details, evidence URLs, coordinates, or free text here.
 */
function sanitizePoliceRealtimeEvent(unitId, eventName, payload = {}) {
  if (typeof unitId !== 'string' || !UNIT_ID.test(unitId) || !payload || typeof payload !== 'object' || Array.isArray(payload)) return null;
  if (eventName === 'police_assignment_created' || eventName === 'police_assignment_updated') {
    const { assignmentId, emergencyId, status } = payload;
    if (typeof assignmentId !== 'string' || !ASSIGNMENT_ID.test(assignmentId)) return null;
    if (typeof emergencyId !== 'string' || !EMERGENCY_ID.test(emergencyId)) return null;
    if (status !== undefined && (typeof status !== 'string' || !ASSIGNMENT_STATUSES.has(status))) return null;
    return { unitId, assignmentId, emergencyId, ...(status ? { status } : {}) };
  }
  if (eventName === 'police_unit_status_updated') {
    const status = payload.status;
    if (payload.unitId !== unitId || typeof status !== 'string' || !UNIT_STATUSES.has(status)) return null;
    return { unitId, status };
  }
  return null;
}

module.exports = { sanitizePoliceRealtimeEvent };
