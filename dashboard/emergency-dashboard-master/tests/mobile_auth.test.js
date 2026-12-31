'use strict';
const assert = require('assert');
const { createFirebaseTokenVerifier } = require('../mobile_auth');
(async () => {
  let seen;
  const verify = createFirebaseTokenVerifier({ auth: { verifyIdToken: async (token, checkRevoked) => { seen = { token, checkRevoked }; return { uid: 'uid-real', email: 'user@example.test', exp: 1900000000 }; } } });
  const identity = await verify('a'.repeat(40));
  assert.deepStrictEqual(identity, { uid: 'uid-real', email: 'user@example.test', exp: 1900000000 });
  assert.strictEqual(seen.checkRevoked, true, 'Debe comprobar revocación');
  await assert.rejects(() => verify(null), /Firebase ID token/);
  await assert.rejects(() => verify('short'), /Firebase ID token/);
  console.log('PASS: token presente, UID verificado, revocación y rechazo de token ausente/corto');
})().catch(error => { console.error(error); process.exit(1); });
