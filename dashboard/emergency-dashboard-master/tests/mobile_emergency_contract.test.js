'use strict';

const assert = require('assert');
const { buildCitizenReinforcementEvent, buildCitizenFinalizationRejectionEvent } = require('../mobile_emergency_contract');

const event = buildCitizenReinforcementEvent({
  messageId: 'mobile_reinforcements_request_EMG_42_123',
  emergencyId: 'EMG_42',
  ownerUid: 'firebase-uid-verified',
  trigger: 'volume_up_down_chord',
  location: { latitude: -25.3, longitude: -57.6, quality: 'current_device_fix' }
});

assert.deepStrictEqual(event, {
  id: 'mobile_reinforcements_request_EMG_42_123',
  emergencyId: 'EMG_42',
  type: 'citizen_reinforcement_requested',
  actorType: 'citizen',
  actorId: 'firebase-uid-verified',
  details: {
    notesCode: 'citizen_requested_additional_assistance',
    triggerType: 'volume_up_down_chord',
    locationQuality: 'current_device_fix'
  }
});
assert.strictEqual(JSON.stringify(event).includes('-25.3'), false, 'raw coordinates must not enter the audit event');
assert.strictEqual(
  buildCitizenReinforcementEvent({
    messageId: 'id-2',
    emergencyId: 'EMG_42',
    ownerUid: 'firebase-uid-verified',
    trigger: 'arbitrary-untrusted-trigger',
    location: { quality: 'untrusted-quality' }
  }).details.triggerType,
  'unknown'
);
assert.throws(() => buildCitizenReinforcementEvent({ emergencyId: 'EMG_42', ownerUid: 'uid' }), /messageId/);
assert.throws(() => buildCitizenReinforcementEvent({ messageId: 'id', ownerUid: 'uid' }), /emergencyId/);
assert.throws(() => buildCitizenReinforcementEvent({ messageId: 'id', emergencyId: 'EMG_42' }), /ownerUid/);

const rejection = buildCitizenFinalizationRejectionEvent({
  messageId: 'emergency_finalization_rejected_EMG_42_456',
  emergencyId: 'EMG_42',
  ownerUid: 'firebase-uid-verified'
});
assert.deepStrictEqual(rejection, {
  id: 'emergency_finalization_rejected_EMG_42_456',
  emergencyId: 'EMG_42',
  type: 'citizen_finalization_rejected',
  actorType: 'citizen',
  actorId: 'firebase-uid-verified',
  details: { notesCode: 'citizen_rejected_remote_finalization' }
});
assert.throws(() => buildCitizenFinalizationRejectionEvent({ emergencyId: 'EMG_42', ownerUid: 'uid' }), /messageId/);

console.log('PASS: contrato de refuerzos ciudadanos, allowlist, UID verificado y minimización de ubicación');
