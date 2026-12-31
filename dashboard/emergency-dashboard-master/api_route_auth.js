'use strict';

// Mobile routes use Firebase ID tokens; preview routes use a short-lived HMAC-signed ticket.
// These routes bypass dashboard HMAC middleware only because each has its own authentication.
function requiresDashboardAuth(pathname) {
  if (pathname === '/auth/login') return false;
  if (typeof pathname === 'string' && (pathname.startsWith('/police/mobile/') || pathname.startsWith('/mobile/emergencies/') || pathname.startsWith('/evidence/preview/'))) return false;
  return true;
}

module.exports = { requiresDashboardAuth };
