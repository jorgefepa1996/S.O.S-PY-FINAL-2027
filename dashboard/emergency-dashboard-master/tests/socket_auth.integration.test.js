'use strict';

const assert = require('node:assert/strict');
const http = require('node:http');
const { Server } = require('socket.io');
const { io: createClient } = require('socket.io-client');
const {
  createMobileSocketAuthMiddleware,
  createPoliceSocketAuthMiddleware
} = require('../socket_auth');

function connect(url, namespace, token) {
  return new Promise((resolve, reject) => {
    const client = createClient(url + namespace, {
      auth: token ? { firebaseIdToken: token } : {},
      transports: ['websocket'],
      reconnection: false,
      timeout: 3000
    });
    const timer = setTimeout(() => {
      client.close();
      reject(new Error('Socket.IO connection timed out'));
    }, 4000);
    client.once('connect', () => {
      clearTimeout(timer);
      resolve(client);
    });
    client.once('connect_error', error => {
      clearTimeout(timer);
      client.close();
      reject(error);
    });
  });
}

function expectConnectionError(url, namespace, token, expectedCode) {
  return connect(url, namespace, token).then(client => {
    client.close();
    throw new Error('Connection unexpectedly accepted');
  }, error => {
    assert.equal(error.message, expectedCode);
  });
}

async function main() {
  const httpServer = http.createServer();
  const io = new Server(httpServer, { transports: ['websocket'] });
  const identities = new Map([
    ['citizen-test-token-0123456789', { uid: 'citizen-test-uid', email: 'citizen@example.test', exp: 1900000000 }],
    ['police-test-token-0123456789', { uid: 'police-test-uid', exp: 1900000000 }],
    ['inactive-test-token-0123456789', { uid: 'inactive-police-uid', exp: 1900000000 }]
  ]);
  const verifyFirebaseIdToken = async token => {
    if (typeof token !== 'string' || !token.trim()) {
      const error = new Error('Firebase token missing');
      error.code = 'auth/argument-error';
      throw error;
    }
    if (!identities.has(token)) {
      const error = new Error('Firebase token rejected');
      error.code = 'auth/invalid-token';
      throw error;
    }
    return identities.get(token);
  };
  const getPoliceUnitForAgent = async uid => {
    if (uid === 'police-test-uid') return { id: 'unit-demo-001', status: 'available' };
    if (uid === 'inactive-police-uid') return { id: 'unit-demo-002', status: 'out_of_service' };
    return null;
  };

  io.of('/mobile').use(createMobileSocketAuthMiddleware({ verifyFirebaseIdToken }));
  io.of('/mobile').on('connection', socket => {
    socket.on('request_identity', () => socket.emit('authenticated_identity', socket.data.mobileUser));
  });
  io.of('/police').use(createPoliceSocketAuthMiddleware({ verifyFirebaseIdToken, getPoliceUnitForAgent }));
  io.of('/police').on('connection', socket => {
    socket.on('request_identity', () => socket.emit('authenticated_identity', socket.data.policeAgent));
  });

  try {
    await new Promise((resolve, reject) => httpServer.listen(0, '127.0.0.1', error => error ? reject(error) : resolve()));
    const url = 'http://127.0.0.1:' + httpServer.address().port;

    await expectConnectionError(url, '/mobile', null, 'MOBILE_AUTH_REQUIRED');
    await expectConnectionError(url, '/mobile', 'untrusted-token-0123456789', 'MOBILE_AUTH_INVALID');
    const citizen = createClient(url + '/mobile', { auth: { firebaseIdToken: 'citizen-test-token-0123456789' }, transports: ['websocket'], reconnection: false });
    const citizenIdentityPromise = new Promise(resolve => citizen.once('authenticated_identity', resolve));
    await new Promise((resolve, reject) => { citizen.once('connect', resolve); citizen.once('connect_error', reject); });
    citizen.emit('request_identity');
    const citizenIdentity = await citizenIdentityPromise;
    assert.deepEqual(citizenIdentity, { uid: 'citizen-test-uid', email: 'citizen@example.test' });
    citizen.close();

    await expectConnectionError(url, '/police', null, 'POLICE_AUTH_INVALID');
    await expectConnectionError(url, '/police', 'inactive-test-token-0123456789', 'POLICE_UNIT_NOT_ACTIVE');
    const police = createClient(url + '/police', { auth: { firebaseIdToken: 'police-test-token-0123456789' }, transports: ['websocket'], reconnection: false });
    const policeIdentityPromise = new Promise(resolve => police.once('authenticated_identity', resolve));
    await new Promise((resolve, reject) => { police.once('connect', resolve); police.once('connect_error', reject); });
    police.emit('request_identity');
    const policeIdentity = await policeIdentityPromise;
    assert.deepEqual(policeIdentity, { uid: 'police-test-uid', unitId: 'unit-demo-001' });
    police.close();

    console.log('PASS: Socket.IO mobile/police middleware, missing/invalid token rejection, active-unit authorization and verified UID binding');
  } finally {
    await new Promise(resolve => io.close(resolve));
    if (httpServer.listening) await new Promise(resolve => httpServer.close(resolve));
  }
}

main().catch(error => {
  console.error('FAIL: Socket.IO authentication middleware integration:', error);
  process.exitCode = 1;
});
