'use strict';
// This test launches only a loopback HTTP server backed by a temporary SQLite database.
const assert = require('node:assert/strict');
const { spawn } = require('node:child_process');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const net = require('node:net');
const Database = require('../database');

async function freePort() {
  const socket = net.createServer();
  await new Promise((resolve, reject) => socket.once('error', reject).listen(0, '127.0.0.1', resolve));
  const port = socket.address().port;
  await new Promise((resolve, reject) => socket.close(error => error ? reject(error) : resolve()));
  return port;
}
async function json(url, options = {}) {
  const response = await fetch(url, { ...options, headers: { ...(options.body ? { 'content-type': 'application/json' } : {}), ...options.headers } });
  return { status: response.status, body: await response.json() };
}
async function main() {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'sospy-http-test-'));
  const dbPath = path.join(root, 'db', 'test.sqlite');
  const port = await freePort();
  const base = 'http://127.0.0.1:' + port;
  const password = 'Test-Only-Admin-Password-2026!';
  const secret = 'test-only-secret-for-http-validation-0123456789';
  const emergencyId = 'EMG_HTTP_TEST_001';
  const unitId = 'unit_12345678-1234-4234-8234-123456789012';
  let db;
  let child;
  let logs = '';
  try {
    process.env.SOSPY_DATABASE_PATH = dbPath;
    process.env.SOSPY_MIGRATION_BACKUP_DIR = path.join(root, 'migration');
    db = new Database();
    await db.schemaReady;
    await db.authReady;
    await db.createEmergency({
      id: emergencyId, ownerUid: 'citizen-http-fake-uid', triggerType: 'manual',
      status: 'active', activatedAt: new Date().toISOString(),
      location: { latitude: -25.2637, longitude: -57.5759, accuracy: 10, quality: 'high', source: 'test' },
      userProfile: { fullName: 'Ciudadano ficticio' }, medicalProfile: {}, contacts: [], comments: []
    });
    await db.savePoliceUnit({ id: unitId, unitCode: 'HTTP-DEMO', department: 'Unidad de prueba', status: 'available' });
    await db.bindPoliceAgent(unitId, 'police-http-fake-uid');
    await db.close();
    db = null;

    child = spawn(process.execPath, ['server.js'], {
      cwd: path.resolve(__dirname, '..'),
      env: { ...process.env, PORT: String(port), NODE_ENV: 'test', SOSPY_JWT_SECRET: secret,
        SOSPY_ADMIN_USERNAME: 'sospy_test_admin', SOSPY_ADMIN_PASSWORD: password,
        SOSPY_DATABASE_PATH: dbPath, SOSPY_MIGRATION_BACKUP_DIR: path.join(root, 'migration'),
        SOSPY_BACKUP_INTERVAL_HOURS: '0', SOSPY_EVIDENCE_BACKUP_INTERVAL_HOURS: '0' },
      stdio: ['ignore', 'pipe', 'pipe']
    });
    child.stdout.on('data', chunk => { logs += chunk.toString(); });
    child.stderr.on('data', chunk => { logs += chunk.toString(); });
    const deadline = Date.now() + 20000;
    let ready = false;
    while (Date.now() < deadline) {
      if (child.exitCode !== null) throw new Error('server exited: ' + logs);
      try {
        const response = await fetch(base + '/health/live');
        if (response.ok) { ready = true; break; }
      } catch (_) {}
      await new Promise(resolve => setTimeout(resolve, 150));
    }
    assert.ok(ready, 'server must start: ' + logs);

    const rejected = await json(base + '/api/emergencies/' + emergencyId + '/units');
    assert.equal(rejected.status, 401, 'dashboard API must reject missing session');

    const login = await json(base + '/api/auth/login', { method: 'POST',
      body: JSON.stringify({ username: 'sospy_test_admin', password }) });
    assert.equal(login.status, 200, 'test admin login: ' + JSON.stringify(login.body));
    assert.ok(login.body.token);
    const headers = { authorization: 'Bearer ' + login.body.token };

    const assigned = await json(base + '/api/emergencies/' + emergencyId + '/assign-unit', {
      method: 'POST', headers, body: JSON.stringify({ unitId })
    });
    assert.equal(assigned.status, 201, 'assignment: ' + JSON.stringify(assigned.body));
    assert.ok(assigned.body.assignment.assignmentId || assigned.body.assignment.id);

    const units = await json(base + '/api/emergencies/' + emergencyId + '/units', { headers });
    assert.equal(units.status, 200);
    assert.equal(units.body.assignments.length, 1);
    assert.equal(units.body.assignments[0].status, 'assigned');

    console.log('PASS: servidor HTTP real, autenticación de Dashboard, asignación autorizada y consulta persistida');
  } finally {
    if (child && child.exitCode === null) {
      child.kill('SIGTERM');
      await Promise.race([new Promise(resolve => child.once('exit', resolve)), new Promise(resolve => setTimeout(resolve, 4000))]);
      if (child.exitCode === null) child.kill('SIGKILL');
    }
    if (db) await db.close();
    delete process.env.SOSPY_DATABASE_PATH;
    delete process.env.SOSPY_MIGRATION_BACKUP_DIR;
    fs.rmSync(root, { recursive: true, force: true });
  }
}
main().catch(error => { console.error('FAIL:', error); process.exitCode = 1; });
