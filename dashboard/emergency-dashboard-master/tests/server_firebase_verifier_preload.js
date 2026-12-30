'use strict';

// This preload is used only by the integration test child process via --require.
// It replaces the server's imported Firebase verifier in that process only;
// production server startup never loads this file or reads a test-token setting.
const Module = require('node:module');
const path = require('node:path');
const originalLoad = Module._load;
console.log('[TEST-ONLY] Firebase verifier preload active');
const testTokenExpiry = Math.floor(Date.now() / 1000) + 3600;
const identities = new Map([
  ['sospy-test-citizen-token-2026-0001', { uid: 'sospy-test-citizen-uid-001', email: 'citizen@example.test', exp: testTokenExpiry }],
  ['sospy-test-police-token-2026-0001', { uid: 'sospy-test-police-uid-001', email: 'police@example.test', exp: testTokenExpiry }]
]);

Module._load = function(request, parent, isMain) {
  if (request === './mobile_auth' && parent && path.basename(parent.filename) === 'server.js') {
    console.log('[TEST-ONLY] Intercepting server Firebase verifier import');
    return {
      createFirebaseTokenVerifier: () => async token => {
        console.log('[TEST-ONLY] Firebase token verifier invoked for', token === 'sospy-test-citizen-token-2026-0001' ? 'citizen' : token === 'sospy-test-police-token-2026-0001' ? 'police' : 'unknown');
        if (typeof token !== 'string' || token.length < 20) {
          const error = new Error('Test token missing');
          error.code = 'auth/argument-error';
          throw error;
        }
        const identity = identities.get(token);
        if (!identity) {
          const error = new Error('Test token rejected');
          error.code = 'auth/invalid-token';
          throw error;
        }
        return { ...identity };
      }
    };
  }
  return originalLoad.call(this, request, parent, isMain);
};
