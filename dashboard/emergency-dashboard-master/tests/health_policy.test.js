const assert = require('assert');
const { isServiceReady } = require('../health_policy');
const checks = { database:true, firebaseAdmin:true, sessionSecret:true, evidenceStorage:true, nodeFetch:true };
assert.strictEqual(isServiceReady(checks), true);
assert.strictEqual(isServiceReady({ ...checks, database:false }), false);
assert.strictEqual(isServiceReady({ ...checks, evidenceStorage:false }), false);
assert.strictEqual(isServiceReady(null), false);
console.log('health_policy.test.js: PASS');
