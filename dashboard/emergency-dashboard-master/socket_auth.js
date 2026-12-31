'use strict';

// Reusable Socket.IO authentication middleware. Production supplies the Firebase
// Admin verifier; tests may inject a verifier without changing production policy.
function createMobileSocketAuthMiddleware({ verifyFirebaseIdToken }) {
  if (typeof verifyFirebaseIdToken !== 'function') {
    throw new TypeError('verifyFirebaseIdToken is required');
  }
  return async function mobileSocketAuth(socket, next) {
    try {
      const token = socket.handshake.auth && socket.handshake.auth.firebaseIdToken;
      const identity = await verifyFirebaseIdToken(token);
      if (!identity || typeof identity.uid !== 'string' || !identity.uid) {
        return next(new Error('MOBILE_AUTH_REQUIRED'));
      }
      socket.data.mobileUser = { uid: identity.uid, email: identity.email || null };
      socket.data.mobileTokenExpiresAt = Number(identity.exp) || null;
      return next();
    } catch (error) {
      return next(new Error(error && error.code === 'auth/argument-error'
        ? 'MOBILE_AUTH_REQUIRED'
        : 'MOBILE_AUTH_INVALID'));
    }
  };
}

function createPoliceSocketAuthMiddleware({ verifyFirebaseIdToken, getPoliceUnitForAgent }) {
  if (typeof verifyFirebaseIdToken !== 'function' || typeof getPoliceUnitForAgent !== 'function') {
    throw new TypeError('Firebase verifier and police-unit resolver are required');
  }
  return async function policeSocketAuth(socket, next) {
    try {
      const token = socket.handshake.auth && socket.handshake.auth.firebaseIdToken;
      const identity = await verifyFirebaseIdToken(token);
      if (!identity || typeof identity.uid !== 'string' || !identity.uid) {
        return next(new Error('POLICE_AUTH_REQUIRED'));
      }
      const unit = await getPoliceUnitForAgent(identity.uid);
      if (!unit || unit.status === 'out_of_service') {
        return next(new Error('POLICE_UNIT_NOT_ACTIVE'));
      }
      socket.data.policeAgent = { uid: identity.uid, unitId: unit.id };
      socket.data.policeTokenExpiresAt = Number(identity.exp) || null;
      return next();
    } catch (error) {
      return next(new Error('POLICE_AUTH_INVALID'));
    }
  };
}

module.exports = { createMobileSocketAuthMiddleware, createPoliceSocketAuthMiddleware };
