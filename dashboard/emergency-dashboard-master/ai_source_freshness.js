'use strict';
function classifySourceFreshness(observedAt, now = Date.now()) {
  if (!observedAt) return { freshness:'unknown', ageSeconds:null };
  const timestamp = Date.parse(observedAt);
  if (!Number.isFinite(timestamp)) return { freshness:'unknown', ageSeconds:null };
  const ageMs = now - timestamp;
  if (ageMs < -60000) return { freshness:'future', ageSeconds:null };
  const ageSeconds = Math.max(0, Math.round(ageMs / 1000));
  if (ageMs <= 120000) return { freshness:'fresh', ageSeconds };
  if (ageMs <= 300000) return { freshness:'recent', ageSeconds };
  return { freshness:'stale', ageSeconds };
}
module.exports = { classifySourceFreshness };
