'use strict';

const ALLOWED_REINFORCEMENT_TRIGGERS = new Set([
  'manual_long_press',
  'shake',
  'physical_volume_buttons',
  'volume_up_down_chord',
  'android_widget',
  'physical_power_button'
]);

const ALLOWED_LOCATION_QUALITIES = new Set([
  'high',
  'approximate',
  'low',
  'low_stale',
  'unknown',
  'current_device_fix'
]);

function buildCitizenReinforcementEvent({ messageId, emergencyId, ownerUid, trigger, location }) {
  if (typeof messageId !== 'string' || !messageId.trim()) {
    throw new TypeError('messageId es obligatorio para idempotencia');
  }
  if (typeof emergencyId !== 'string' || !emergencyId.trim()) {
    throw new TypeError('emergencyId es obligatorio');
  }
  if (typeof ownerUid !== 'string' || !ownerUid.trim()) {
    throw new TypeError('ownerUid verificado es obligatorio');
  }

  const safeTrigger = typeof trigger === 'string' && ALLOWED_REINFORCEMENT_TRIGGERS.has(trigger)
    ? trigger
    : 'unknown';
  const requestedQuality = location && typeof location.quality === 'string'
    ? location.quality
    : 'unknown';
  const locationQuality = ALLOWED_LOCATION_QUALITIES.has(requestedQuality)
    ? requestedQuality
    : 'unknown';

  return {
    id: messageId,
    emergencyId,
    type: 'citizen_reinforcement_requested',
    actorType: 'citizen',
    actorId: ownerUid,
    details: {
      notesCode: 'citizen_requested_additional_assistance',
      triggerType: safeTrigger,
      locationQuality
    }
  };
}

function buildCitizenFinalizationRejectionEvent({ messageId, emergencyId, ownerUid }) {
  if (typeof messageId !== 'string' || !messageId.trim()) {
    throw new TypeError('messageId es obligatorio para idempotencia');
  }
  if (typeof emergencyId !== 'string' || !emergencyId.trim()) {
    throw new TypeError('emergencyId es obligatorio');
  }
  if (typeof ownerUid !== 'string' || !ownerUid.trim()) {
    throw new TypeError('ownerUid verificado es obligatorio');
  }
  return {
    id: messageId,
    emergencyId,
    type: 'citizen_finalization_rejected',
    actorType: 'citizen',
    actorId: ownerUid,
    details: { notesCode: 'citizen_rejected_remote_finalization' }
  };
}

module.exports = {
  buildCitizenReinforcementEvent,
  buildCitizenFinalizationRejectionEvent
};
