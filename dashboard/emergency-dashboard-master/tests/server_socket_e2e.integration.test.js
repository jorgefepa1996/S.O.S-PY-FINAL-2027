'use strict';

// End-to-end test of the real server process. Firebase token verification is
// replaced only inside the child process by a test preload passed with --require.
const assert = require('node:assert/strict');
const { spawn } = require('node:child_process');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const net = require('node:net');
const { io: createClient } = require('socket.io-client');
const Database = require('../database');
const { sanitizePoliceRealtimeEvent } = require('../police_realtime_policy');

const CITIZEN_TOKEN = 'sospy-test-citizen-token-2026-0001';
const POLICE_TOKEN = 'sospy-test-police-token-2026-0001';
const EMERGENCY_ID = 'EMG_SOCKET_E2E_20261230_001';
const UNIT_ID = 'unit_12345678-1234-4234-8234-123456789012';

async function freePort() {
  const listener = net.createServer();
  await new Promise((resolve, reject) => listener.once('error', reject).listen(0, '127.0.0.1', resolve));
  const port = listener.address().port;
  await new Promise((resolve, reject) => listener.close(error => error ? reject(error) : resolve()));
  return port;
}
function waitForEvent(socket, eventName, predicate = () => true, timeoutMs = 12000, label = eventName) {
  return new Promise((resolve, reject) => {
    const timer = setTimeout(() => {
      socket.off(eventName, onEvent);
      reject(new Error('Timed out waiting for ' + label + ' (Socket.IO event ' + eventName + ')'));
    }, timeoutMs);
    function onEvent(payload) {
      if (!predicate(payload)) return;
      clearTimeout(timer);
      socket.off(eventName, onEvent);
      resolve(payload);
    }
    socket.on(eventName, onEvent);
  });
}
async function connectSocket(url, namespace, token, options = {}) {
  const socket = createClient(url + namespace, {
    auth: options.dashboard ? { token } : { firebaseIdToken: token },
    transports: ['websocket'],
    reconnection: false,
    timeout: 12000
  });
  await new Promise((resolve, reject) => {
    const timer = setTimeout(() => reject(new Error('Connection timeout: ' + namespace)), 13000);
    socket.once('connect', () => { clearTimeout(timer); resolve(); });
    socket.once('connect_error', error => { clearTimeout(timer); reject(error); });
  });
  return socket;
}
async function request(url, options = {}) {
  const response = await fetch(url, {
    ...options,
    headers: {
      ...(options.body ? { 'content-type': 'application/json' } : {}),
      ...(options.headers || {})
    }
  });
  let body;
  try { body = await response.json(); } catch (_) { body = null; }
  return { status: response.status, body };
}
async function stopChild(child) {
  if (!child || child.exitCode !== null) return;
  child.kill('SIGTERM');
  await Promise.race([
    new Promise(resolve => child.once('exit', resolve)),
    new Promise(resolve => setTimeout(resolve, 4000))
  ]);
  if (child.exitCode === null) child.kill('SIGKILL');
}
async function main() {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'sospy-server-socket-e2e-'));
  const databasePath = path.join(root, 'db', 'sospy-e2e.sqlite');
  const migrationPath = path.join(root, 'migration');
  const preloadPath = path.join(__dirname, 'server_firebase_verifier_preload.js');
  const port = await freePort();
  const baseUrl = 'http://127.0.0.1:' + port;
  const adminUsername = 'sospy_socket_e2e_admin';
  const adminPassword = 'Test-Only-Admin-Password-2026!';
  const jwtSecret = 'test-only-dashboard-jwt-secret-0123456789-abcdef';
  const previousDatabasePath = process.env.SOSPY_DATABASE_PATH;
  const previousMigrationPath = process.env.SOSPY_MIGRATION_BACKUP_DIR;
  let database;
  let child;
  let dashboard;
  let citizen;
  let police;
  let logs = '';

  try {
    process.env.SOSPY_DATABASE_PATH = databasePath;
    process.env.SOSPY_MIGRATION_BACKUP_DIR = migrationPath;
    database = new Database();
    await database.schemaReady;
    await database.authReady;
    await database.savePoliceUnit({
      id: UNIT_ID,
      unitCode: 'E2E-DEMO-911',
      department: 'Unidad ficticia Socket.IO',
      status: 'available'
    });
    await database.bindPoliceAgent(UNIT_ID, 'sospy-test-police-uid-001');
    await database.close();
    database = null;

    child = spawn(process.execPath, ['--require', preloadPath, 'server.js'], {
      cwd: path.resolve(__dirname, '..'),
      env: {
        ...process.env,
        PORT: String(port),
        NODE_ENV: 'test',
        SOSPY_JWT_SECRET: jwtSecret,
        SOSPY_ADMIN_USERNAME: adminUsername,
        SOSPY_ADMIN_PASSWORD: adminPassword,
        SOSPY_DATABASE_PATH: databasePath,
        SOSPY_MIGRATION_BACKUP_DIR: migrationPath,
        SOSPY_BACKUP_INTERVAL_HOURS: '0',
        SOSPY_EVIDENCE_BACKUP_INTERVAL_HOURS: '0'
      },
      stdio: ['ignore', 'pipe', 'pipe']
    });
    child.stdout.on('data', chunk => { logs += chunk.toString(); });
    child.stderr.on('data', chunk => { logs += chunk.toString(); });

    const startupDeadline = Date.now() + 20000;
    let ready = false;
    while (Date.now() < startupDeadline) {
      if (child.exitCode !== null) throw new Error('Real server exited during startup: ' + logs);
      try {
        const response = await fetch(baseUrl + '/health/live');
        if (response.ok) { ready = true; break; }
      } catch (_) {}
      await new Promise(resolve => setTimeout(resolve, 150));
    }
    assert.ok(ready, 'real server must start successfully: ' + logs);

    const login = await request(baseUrl + '/api/auth/login', {
      method: 'POST',
      body: JSON.stringify({ username: adminUsername, password: adminPassword })
    });
    assert.equal(login.status, 200, 'dashboard test admin login: ' + JSON.stringify(login.body));
    assert.ok(login.body && login.body.token);

    dashboard = await connectSocket(baseUrl, '/dashboard', login.body.token, { dashboard: true });
    citizen = await connectSocket(baseUrl, '/mobile', CITIZEN_TOKEN);
    police = await connectSocket(baseUrl, '/police', POLICE_TOKEN);
    const dashboardEmergency = waitForEvent(dashboard, 'message', data => data && data.type === 'emergency_activated', 12000, 'Dashboard emergency_activated broadcast');

    const citizenAck = waitForEvent(citizen, 'message', data =>
      data && data.type === 'emergency_received_ack' && data.emergencyId === EMERGENCY_ID,
      12000, 'citizen emergency_received_ack'
    );
    citizen.emit('message', {
      type: 'emergency_activated',
      messageId: 'citizen-e2e-message-0001',
      emergencyId: EMERGENCY_ID,
      triggerType: 'manual',
      originalTimestamp: new Date().toISOString(),
      userProfile: { fullName: 'Ciudadano ficticio E2E' },
      medicalProfile: {},
      contacts: [],
      location: {
        latitude: -25.2637,
        longitude: -57.5759,
        accuracy: 12,
        quality: 'high',
        source: 'test'
      }
    });
    const [ack, dashboardEvent] = await Promise.all([citizenAck, dashboardEmergency]);
    assert.equal(ack.messageType, 'emergency_activated');
    assert.equal(ack.duplicate, false);
    assert.equal(dashboardEvent.emergency.id, EMERGENCY_ID);
    assert.equal(dashboardEvent.emergency.ownerUid, 'sospy-test-citizen-uid-001');
    assert.ok(police.connected, 'police Socket.IO namespace must be connected');

    const policeAssignmentPromise = waitForEvent(police, 'police_assignment_created', data =>
      data && data.emergencyId === EMERGENCY_ID
    );
    const assignmentResponse = await request(baseUrl + '/api/emergencies/' + EMERGENCY_ID + '/assign-unit', {
      method: 'POST',
      headers: { authorization: 'Bearer ' + login.body.token },
      body: JSON.stringify({ unitId: UNIT_ID })
    });
    assert.equal(assignmentResponse.status, 201, 'dashboard assignment: ' + JSON.stringify(assignmentResponse.body));
    const assignmentId = assignmentResponse.body.assignment.assignmentId || assignmentResponse.body.assignment.id;
    assert.match(assignmentId, /^asg_[A-Za-z0-9-]{20,50}$/);
    const sanitizedAssignmentEvent = sanitizePoliceRealtimeEvent(UNIT_ID, 'police_assignment_created', { assignmentId, emergencyId: EMERGENCY_ID });
    assert.ok(sanitizedAssignmentEvent, 'assignment realtime payload must satisfy the production allowlist: ' + JSON.stringify({ unitId: UNIT_ID, assignmentId, emergencyId: EMERGENCY_ID, assignment: assignmentResponse.body.assignment }));

    const policeAssignment = await policeAssignmentPromise;
    assert.equal(policeAssignment.assignmentId, assignmentId);
    assert.equal(policeAssignment.unitId, UNIT_ID);

    const policeHeaders = { authorization: 'Bearer ' + POLICE_TOKEN };
    const ackResponse = await request(baseUrl + '/api/police/mobile/assignments/' + assignmentId + '/ack', {
      method: 'POST',
      headers: policeHeaders,
      body: JSON.stringify({ clientEventId: 'socket-e2e-ack-0001' })
    });
    assert.equal(ackResponse.status, 200, 'police acknowledgement: ' + JSON.stringify(ackResponse.body));
    assert.equal(ackResponse.body.acknowledged, true);

    const enRouteEvent = waitForEvent(police, 'police_assignment_updated', data => data && data.assignmentId === assignmentId && data.status === 'en_route');
    const enRouteResponse = await request(baseUrl + '/api/police/mobile/assignments/' + assignmentId + '/status', {
      method: 'PATCH',
      headers: policeHeaders,
      body: JSON.stringify({ status: 'en_route', clientEventId: 'socket-e2e-enroute-0001' })
    });
    assert.equal(enRouteResponse.status, 200, 'en-route transition: ' + JSON.stringify(enRouteResponse.body));
    await enRouteEvent;

    const onSceneEvent = waitForEvent(police, 'police_assignment_updated', data => data && data.assignmentId === assignmentId && data.status === 'on_scene');
    const onSceneResponse = await request(baseUrl + '/api/police/mobile/assignments/' + assignmentId + '/status', {
      method: 'PATCH',
      headers: policeHeaders,
      body: JSON.stringify({ status: 'on_scene', clientEventId: 'socket-e2e-onscene-0001' })
    });
    assert.equal(onSceneResponse.status, 200, 'on-scene transition: ' + JSON.stringify(onSceneResponse.body));
    await onSceneEvent;

    const dashboardAssignments = await request(baseUrl + '/api/emergencies/' + EMERGENCY_ID + '/units', {
      headers: { authorization: 'Bearer ' + login.body.token }
    });
    assert.equal(dashboardAssignments.status, 200);
    assert.equal(dashboardAssignments.body.assignments.length, 1);
    assert.equal(dashboardAssignments.body.assignments[0].status, 'on_scene');

    console.log('PASS: server.js real → citizen /mobile SOS → SQLite persistence → Dashboard event → Dashboard unit assignment → police /police event → ACK → en_route → on_scene → Dashboard HTTP reflects final status');
  } catch (error) {
    error.message += '\\nServer output:\\n' + logs;
    throw error;
  } finally {
    for (const socket of [dashboard, citizen, police]) if (socket) socket.close();
    await stopChild(child);
    if (database) await database.close();
    if (previousDatabasePath === undefined) delete process.env.SOSPY_DATABASE_PATH;
    else process.env.SOSPY_DATABASE_PATH = previousDatabasePath;
    if (previousMigrationPath === undefined) delete process.env.SOSPY_MIGRATION_BACKUP_DIR;
    else process.env.SOSPY_MIGRATION_BACKUP_DIR = previousMigrationPath;
  }

  // Re-open only after the server has stopped, then independently verify durable state.
  process.env.SOSPY_DATABASE_PATH = databasePath;
  process.env.SOSPY_MIGRATION_BACKUP_DIR = migrationPath;
  try {
    database = new Database();
    await database.schemaReady;
    const emergency = await database.getEmergencyById(EMERGENCY_ID);
    assert.ok(emergency, 'SOS must remain persisted after the real server exits');
    assert.equal(emergency.ownerUid, 'sospy-test-citizen-uid-001');
    const assignments = await database.getEmergencyUnitAssignments(EMERGENCY_ID);
    assert.equal(assignments.length, 1);
    assert.equal(assignments[0].status, 'on_scene');
    const events = await database.getEmergencyEvents(EMERGENCY_ID);
    assert.ok(events.some(event => event.event_type === 'police_assignment_acknowledged'));
    assert.ok(events.some(event => event.event_type === 'police_unit_en_route'));
    assert.ok(events.some(event => event.event_type === 'police_unit_on_scene'));
    console.log('PASS: SQLite durable state independently verified after server shutdown');
  } finally {
    if (database) await database.close();
    if (previousDatabasePath === undefined) delete process.env.SOSPY_DATABASE_PATH;
    else process.env.SOSPY_DATABASE_PATH = previousDatabasePath;
    if (previousMigrationPath === undefined) delete process.env.SOSPY_MIGRATION_BACKUP_DIR;
    else process.env.SOSPY_MIGRATION_BACKUP_DIR = previousMigrationPath;
    fs.rmSync(root, { recursive: true, force: true });
  }
}

main().catch(error => {
  console.error('FAIL: real-server citizen-to-police Socket.IO E2E:', error);
  process.exitCode = 1;
});
