'use strict';

function haversineMeters(lat1, lon1, lat2, lon2) {
  const toRad = value => value * Math.PI / 180;
  const dLat = toRad(lat2 - lat1);
  const dLon = toRad(lon2 - lon1);
  const a = Math.sin(dLat / 2) ** 2 + Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) * Math.sin(dLon / 2) ** 2;
  return 6371000 * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

function recommendPoliceUnits({ emergencyLocation, units, now = Date.now(), maxAgeMs = 120000, maxAccuracyMeters = 100, limit = 10 }) {
  if (!emergencyLocation || emergencyLocation.latitude === null || emergencyLocation.latitude === undefined || String(emergencyLocation.latitude).trim() === '' || emergencyLocation.longitude === null || emergencyLocation.longitude === undefined || String(emergencyLocation.longitude).trim() === '') {
    return { recommendations:[], excluded:{ unavailable:0, unstaffed:0, stale:0, inaccurate:0, invalid:0 }, reason:'emergency_location_unavailable' };
  }
  const lat = Number(emergencyLocation.latitude);
  const lon = Number(emergencyLocation.longitude);
  if (!Number.isFinite(lat) || lat < -90 || lat > 90 || !Number.isFinite(lon) || lon < -180 || lon > 180) {
    return { recommendations:[], excluded:{ unavailable:0, unstaffed:0, stale:0, inaccurate:0, invalid:0 }, reason:'emergency_location_unavailable' };
  }
  const excluded = { unavailable:0, unstaffed:0, stale:0, inaccurate:0, invalid:0 };
  const recommendations = [];
  for (const unit of Array.isArray(units) ? units : []) {
    if (unit.status !== 'available') { excluded.unavailable++; continue; }
    if (!(unit.agent_assigned === 1 || unit.agent_assigned === true)) { excluded.unstaffed++; continue; }
    if (unit.latitude === null || unit.latitude === undefined || String(unit.latitude).trim() === '' || unit.longitude === null || unit.longitude === undefined || String(unit.longitude).trim() === '') { excluded.invalid++; continue; }
    const unitLat = Number(unit.latitude);
    const unitLon = Number(unit.longitude);
    if (!Number.isFinite(unitLat) || unitLat < -90 || unitLat > 90 || !Number.isFinite(unitLon) || unitLon < -180 || unitLon > 180) { excluded.invalid++; continue; }
    const capturedAt = Date.parse(unit.location_updated_at || '');
    const ageMs = now - capturedAt;
    if (!Number.isFinite(capturedAt) || ageMs < 0 || ageMs > maxAgeMs) { excluded.stale++; continue; }
    if (unit.location_accuracy === null || unit.location_accuracy === undefined || unit.location_accuracy === '') { excluded.inaccurate++; continue; }
    const accuracy = Number(unit.location_accuracy);
    if (!Number.isFinite(accuracy) || accuracy < 0 || accuracy > maxAccuracyMeters) { excluded.inaccurate++; continue; }
    recommendations.push({
      unitId:unit.id,
      unitCode:unit.unit_code,
      department:unit.department,
      distanceMeters:Math.round(haversineMeters(lat, lon, unitLat, unitLon)),
      locationAgeSeconds:Math.round(ageMs / 1000),
      accuracyMeters:Math.round(accuracy),
      locationSource:unit.location_source || 'unknown',
      locationQuality:accuracy <= 25 ? 'high' : 'approximate'
    });
  }
  recommendations.sort((a,b)=>a.distanceMeters-b.distanceMeters);
  return { recommendations:recommendations.slice(0, Math.max(1, Math.min(20, Number(limit) || 10))), excluded, reason:recommendations.length ? null : 'no_trusted_available_units' };
}

module.exports = { haversineMeters, recommendPoliceUnits };
