'use strict';

const ALLOWED_SEARCH_SOURCES = new Set([
  'enrolled_face_templates',
  'enrolled_voice_templates',
  'authorized_camera_feed',
  'authorized_audio_feed',
  'official_telecom_response',
  'official_identity_records'
]);

const REQUIRED_PERMISSIONS = ['identity.search', 'identity.search.audit'];

function validateAuthorizedIdentitySearch(request, now = Date.now()) {
  const errors = [];
  const value = request && typeof request === 'object' ? request : {};
  const permissions = Array.isArray(value.permissions) ? value.permissions : [];
  const sources = Array.isArray(value.sourceTypes) ? value.sourceTypes : [];
  const expiresAt = Date.parse(value.expiresAt || '');

  if (typeof value.operatorUid !== 'string' || !value.operatorUid.trim()) errors.push('operator_uid_required');
  if (typeof value.caseId !== 'string' || !value.caseId.trim()) errors.push('case_id_required');
  if (typeof value.targetSubjectId !== 'string' || !value.targetSubjectId.trim()) errors.push('target_subject_required');
  if (typeof value.purpose !== 'string' || !value.purpose.trim()) errors.push('purpose_required');
  if (typeof value.authorizationReference !== 'string' || !value.authorizationReference.trim()) errors.push('authorization_reference_required');
  for (const permission of REQUIRED_PERMISSIONS) {
    if (!permissions.includes(permission)) errors.push('permission_required:' + permission);
  }
  if (!sources.length) errors.push('source_type_required');
  if (sources.some(source => !ALLOWED_SEARCH_SOURCES.has(source))) errors.push('source_type_not_allowed');
  if (!Number.isFinite(expiresAt) || expiresAt <= now) errors.push('authorization_expired_or_invalid');
  if (Number.isFinite(expiresAt) && expiresAt - now > 24 * 60 * 60 * 1000) errors.push('authorization_window_too_long');

  return {
    allowed: errors.length === 0,
    errors,
    auditRequired: true,
    humanReviewRequired: true,
    sensorActivationAllowed: false,
    scope: errors.length === 0 ? {
      operatorUid: value.operatorUid.trim(),
      caseId: value.caseId.trim(),
      targetSubjectId: value.targetSubjectId.trim(),
      purpose: value.purpose.trim(),
      authorizationReference: value.authorizationReference.trim(),
      sourceTypes: [...new Set(sources)],
      expiresAt: new Date(expiresAt).toISOString()
    } : null
  };
}

module.exports = { ALLOWED_SEARCH_SOURCES, validateAuthorizedIdentitySearch };
