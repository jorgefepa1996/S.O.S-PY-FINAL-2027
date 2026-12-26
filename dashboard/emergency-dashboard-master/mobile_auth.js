'use strict';

// Verificación de Firebase ID tokens. No acepta UID enviado por el cliente.
// Inicialización diferida para permitir tests unitarios sin credenciales reales.
function createFirebaseTokenVerifier(options = {}) {
  let auth = options.auth || null;
  let initializationError = null;

  function getAuth() {
    if (auth) return auth;
    if (initializationError) throw initializationError;
    try {
      const admin = require('firebase-admin');
      if (!admin.apps.length) {
        const projectId = process.env.FIREBASE_PROJECT_ID;
        const serviceAccountJson = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;
        if (serviceAccountJson) {
          const serviceAccount = JSON.parse(serviceAccountJson);
          admin.initializeApp({ credential: admin.credential.cert(serviceAccount), projectId: projectId || serviceAccount.project_id });
        } else {
          // ADC solo funciona si el entorno de despliegue tiene identidad de servicio configurada.
          admin.initializeApp({ credential: admin.credential.applicationDefault(), ...(projectId ? { projectId } : {}) });
        }
      }
      auth = admin.auth();
      return auth;
    } catch (error) {
      initializationError = error;
      throw error;
    }
  }

  return async function verifyFirebaseIdToken(token) {
    if (typeof token !== 'string' || token.length < 20 || token.length > 10000) {
      const error = new Error('Firebase ID token ausente o inválido');
      error.code = 'auth/argument-error';
      throw error;
    }
    const decoded = await getAuth().verifyIdToken(token, true);
    if (!decoded || typeof decoded.uid !== 'string' || !decoded.uid) {
      const error = new Error('Token sin UID válido');
      error.code = 'auth/invalid-token';
      throw error;
    }
    return { uid: decoded.uid, email: decoded.email || null, exp: decoded.exp }; 
  };
}

module.exports = { createFirebaseTokenVerifier };
