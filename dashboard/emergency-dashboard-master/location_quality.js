'use strict';

const SOURCES = new Set(['gps', 'network', 'fused', 'manual', 'unknown']);

function normalizeLocation(input, now = Date.now()) {
  if (!input || typeof input !== 'object') return { ok: false, reason: 'LOCATION_MISSING' };
  if (input.latitude == null || input.longitude == null || input.latitude === '' || input.longitude === '') {
    return { ok: false, reason: 'LOCATION_COORDINATES_MISSING' };
  }
  const latitude = Number(input.latitude);
  const longitude = Number(input.longitude);
  if (!Number.isFinite(latitude) || latitude < -90 || latitude > 90 ||
      !Number.isFinite(longitude) || longitude < -180 || longitude > 180) {
    return { ok: false, reason: 'LOCATION_COORDINATES_INVALID' };
  }
  const rawAccuracy = input.accuracy == null ? null : Number(input.accuracy);
  const accuracy = Number.isFinite(rawAccuracy) && rawAccuracy >= 0 ? rawAccuracy : null;
  const rawSource = String(input.source || 'unknown').toLowerCase();
  const source = SOURCES.has(rawSource) ? rawSource : 'unknown';
  const parsedTime = input.capturedAt ? Date.parse(input.capturedAt) : NaN;
  if (Number.isFinite(parsedTime) && parsedTime > now + 5 * 60 * 1000) return { ok: false, reason: 'LOCATION_TIMESTAMP_IN_FUTURE' };
  const capturedAt = Number.isFinite(parsedTime) ? new Date(parsedTime).toISOString() : new Date(now).toISOString();
  const ageMs = Math.max(0, now - (Number.isFinite(parsedTime) ? parsedTime : now));
  let quality = 'unknown';
  if (accuracy !== null) {
    if (accuracy <= 25) quality = 'high';
    else if (accuracy <= 100) quality = 'approximate';
    else quality = 'low';
  }
  if (ageMs > 5 * 60 * 1000) quality = quality === 'unknown' ? 'stale' : `${quality}_stale`;
  return { ok: true, location: { latitude, longitude, accuracy, source, capturedAt, ageMs, quality,
    address: input.address && typeof input.address === 'object' ? input.address : null } };
}
module.exports = { normalizeLocation };
