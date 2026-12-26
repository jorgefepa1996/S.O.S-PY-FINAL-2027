'use strict';
const crypto = require('crypto');

function signEvidencePreviewToken(claims, secret) {
  if (typeof secret !== 'string' || secret.length < 32) throw new Error('Preview signing secret must be at least 32 characters');
  const payload = Buffer.from(JSON.stringify(claims)).toString('base64url');
  const signature = crypto.createHmac('sha256', secret).update(payload).digest('base64url');
  return `${payload}.${signature}`;
}

function verifyEvidencePreviewToken(token, secret, now = Date.now()) {
  try {
    if (typeof secret !== 'string' || secret.length < 32 || typeof token !== 'string') return null;
    const parts = token.split('.');
    if (parts.length !== 2) return null;
    const [payload, signature] = parts;
    const expected = crypto.createHmac('sha256', secret).update(payload).digest('base64url');
    const actualBuffer = Buffer.from(signature);
    const expectedBuffer = Buffer.from(expected);
    if (actualBuffer.length !== expectedBuffer.length || !crypto.timingSafeEqual(actualBuffer, expectedBuffer)) return null;
    const claims = JSON.parse(Buffer.from(payload, 'base64url').toString('utf8'));
    if (!claims || !claims.userId || !claims.evidenceId || !claims.emergencyId || !Number.isFinite(claims.expiresAt) || claims.expiresAt < now) return null;
    return claims;
  } catch (_) { return null; }
}

module.exports = { signEvidencePreviewToken, verifyEvidencePreviewToken };
