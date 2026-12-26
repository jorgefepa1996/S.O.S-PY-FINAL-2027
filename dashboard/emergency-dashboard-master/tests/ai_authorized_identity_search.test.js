'use strict';
const assert = require('assert');
const { validateAuthorizedIdentitySearch } = require('../ai_authorized_identity_search');

const now = Date.parse('2026-12-26T07:00:00.000Z');
const valid = {
  operatorUid: 'operator-1',
  caseId: 'CASE-204',
  targetSubjectId: 'subject-registered-42',
  purpose: 'Búsqueda específica vinculada al incidente',
  authorizationReference: 'AUTH-2026-204',
  permissions: ['identity.search', 'identity.search.audit', 'source:authorized_camera_feed'],
  sourceTypes: ['enrolled_face_templates', 'authorized_camera_feed'],
  expiresAt: '2026-12-26T07:15:00.000Z'
};
const allowed = validateAuthorizedIdentitySearch(valid, now);
assert.strictEqual(allowed.allowed, true);
assert.strictEqual(allowed.auditRequired, true);
assert.strictEqual(allowed.humanReviewRequired, true);
assert.strictEqual(allowed.sensorActivationAllowed, false);
assert.deepStrictEqual(allowed.scope.sourceTypes, ['enrolled_face_templates', 'authorized_camera_feed']);

for (const field of ['operatorUid', 'caseId', 'targetSubjectId', 'purpose', 'authorizationReference']) {
  const invalid = { ...valid, [field]: '' };
  assert.strictEqual(validateAuthorizedIdentitySearch(invalid, now).allowed, false, field);
}
assert.strictEqual(validateAuthorizedIdentitySearch({ ...valid, permissions: [] }, now).allowed, false);
assert.strictEqual(validateAuthorizedIdentitySearch({ ...valid, sourceTypes: ['arbitrary_microphone'] }, now).allowed, false);
assert.strictEqual(validateAuthorizedIdentitySearch({ ...valid, expiresAt: '2026-12-26T06:59:00.000Z' }, now).allowed, false);
assert.strictEqual(validateAuthorizedIdentitySearch({ ...valid, expiresAt: '2026-12-28T07:00:00.000Z' }, now).allowed, false);
assert.strictEqual(validateAuthorizedIdentitySearch({ ...valid, sourceTypes: [] }, now).allowed, false);
console.log('ai_authorized_identity_search.test.js: PASS');
