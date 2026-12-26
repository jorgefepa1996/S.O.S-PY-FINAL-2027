'use strict';
function createRateLimiter(options = {}) {
  const windowMs = Math.max(1000, Number(options.windowMs) || 60000);
  const maxRequests = Math.max(1, Number(options.maxRequests) || 120);
  const keyGenerator = options.keyGenerator || (req => req.ip || req.socket && req.socket.remoteAddress || 'unknown');
  const entries = new Map();
  return function rateLimitMiddleware(req, res, next) {
    if (req.method === 'OPTIONS') return next();
    const now = Date.now();
    const key = String(keyGenerator(req));
    let entry = entries.get(key);
    if (!entry || now - entry.start >= windowMs) entry = { start:now, count:0 };
    if (entry.count >= maxRequests) {
      const retryAfter = Math.max(1, Math.ceil((entry.start + windowMs - now) / 1000));
      res.setHeader('Retry-After', String(retryAfter));
      return res.status(429).json({ error:'Demasiadas solicitudes. Intentá nuevamente más tarde.' });
    }
    entry.count++;
    entries.set(key, entry);
    if (entries.size > 10000) {
      for (const [entryKey, value] of entries.entries()) if (now - value.start >= windowMs) entries.delete(entryKey);
    }
    return next();
  };
}
module.exports = { createRateLimiter };
