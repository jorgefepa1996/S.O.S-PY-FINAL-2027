'use strict';

const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { performance, monitorEventLoopDelay } = require('node:perf_hooks');
const sqlite3 = require('../sqlite_driver').verbose();
const EmergencyDatabase = require('../database');

const call = (db, method, sql, params = []) =>
  new Promise((resolve, reject) => db[method](sql, params, function (err, row) {
    if (err) reject(err);
    else resolve(method === 'run' ? this.changes : row);
  }));
const run = (db, sql, params) => call(db, 'run', sql, params);
const get = (db, sql, params) => call(db, 'get', sql, params);
const open = file => new Promise((resolve, reject) => {
  let handle;
  handle = new sqlite3.Database(file, err => err ? reject(err) : resolve(handle));
});
const close = db => new Promise((resolve, reject) => db.close(err => err ? reject(err) : resolve()));
const pause = ms => new Promise(resolve => setTimeout(resolve, ms));

function sos(id) {
  return {
    id, ownerUid: 'synthetic-owner', triggerType: 'manual', status: 'active',
    activatedAt: '2026-12-30T00:00:00.000Z', location: {latitude: 0, longitude: 0, accuracy: 15, source: 'test'},
    userProfile: {}, medicalProfile: {}, contacts: [], comments: []
  };
}

async function main() {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'sospy-sos-concurrency-'));
  const originalPath = process.env.SOSPY_DATABASE_PATH;
  const originalBackups = process.env.SOSPY_MIGRATION_BACKUP_DIR;
  const dbPath = path.join(root, 'data', 'sospy.sqlite');
  const backupPath = path.join(root, 'snapshot.sqlite');
  let db;
  try {
    process.env.SOSPY_DATABASE_PATH = dbPath;
    process.env.SOSPY_MIGRATION_BACKUP_DIR = path.join(root, 'migration');
    db = new EmergencyDatabase();
    await Promise.all([db.schemaReady, db.authReady]);

    await run(db.db, 'CREATE TABLE concurrency_probe (id TEXT PRIMARY KEY)');
    let entered, release;
    const started = new Promise(resolve => { entered = resolve; });
    const held = new Promise(resolve => { release = resolve; });
    const rollback = db._runSerializedTransaction(async () => {
      await run(db.db, 'BEGIN IMMEDIATE');
      await run(db.db, 'INSERT INTO concurrency_probe VALUES (?)', ['rolled-back']);
      entered();
      await held;
      await run(db.db, 'ROLLBACK');
    });
    await started;

    const id = 'EMG_SYNTHETIC_CONCURRENT';
    let confirmed = false;
    let unrelatedWriteSettled = false;
    let unrelatedReadSettled = false;
    const pendingSos = db.createEmergency(sos(id)).then(value => { confirmed = true; return value; });
    const pendingWrite = run(db.db, 'INSERT INTO concurrency_probe VALUES (?)', ['durable'])
      .then(value => { unrelatedWriteSettled = true; return value; });
    const pendingRead = get(db.db, 'SELECT id FROM concurrency_probe WHERE id=?', ['rolled-back'])
      .then(value => { unrelatedReadSettled = true; return value; });
    try {
      await pause(80);
      assert.equal(confirmed, false, 'No SOS acknowledgement inside unrelated uncommitted transaction');
      assert.equal(unrelatedWriteSettled, false, 'Unrelated writes wait for transaction owner');
      assert.equal(unrelatedReadSettled, false, 'Unrelated reads cannot observe uncommitted changes');
    } finally {
      release();
      await rollback;
    }
    assert.equal(await pendingSos, 1);
    assert.equal(await pendingWrite, 1);
    assert.equal(await pendingRead, undefined);
    assert.equal((await db.getEmergencyById(id)).id, id);
    assert.equal((await get(db.db, 'SELECT id FROM concurrency_probe WHERE id=?', ['durable'])).id, 'durable');

    const failId = 'EMG_SYNTHETIC_AUDIT_FAILURE';
    await run(db.db, `CREATE TRIGGER test_abort_initial_event
      BEFORE INSERT ON emergency_events
      WHEN NEW.emergency_id = '${failId}'
      BEGIN SELECT RAISE(ABORT, 'synthetic event insert failure'); END`);
    await assert.rejects(db.createEmergency(sos(failId)), /synthetic event insert failure/);
    assert.equal(await db.getEmergencyById(failId), null, 'Failed audit insertion rolls back emergency');
    await run(db.db, 'DROP TRIGGER test_abort_initial_event');
    assert.equal(await db.createEmergency(sos(failId)), 1);
    assert.equal(await db.createEmergency(sos(id)), 0);
    assert.equal((await db.getEmergencyEvents(id)).filter(e => e.event_type === 'emergency_created').length, 1);

    const loadCount = 120;
    const latencies = [];
    const loop = monitorEventLoopDelay({resolution: 10});
    const start = performance.now();
    loop.enable();
    try {
      for (let offset = 0; offset < loadCount; offset += 20) {
        const batch = Array.from({length: Math.min(20, loadCount - offset)}, (_, i) => {
          const key = 'EMG_SYNTHETIC_LOAD_' + (offset + i);
          const at = performance.now();
          return db.createEmergency(sos(key)).then(result => {
            assert.equal(result, 1);
            latencies.push(performance.now() - at);
          });
        });
        await Promise.all(batch);
      }
    } finally { loop.disable(); }
    const elapsed = performance.now() - start;
    latencies.sort((a,b) => a-b);
    const count = await get(db.db, "SELECT COUNT(*) AS total FROM emergencies WHERE id LIKE 'EMG_SYNTHETIC_LOAD_%'");
    const events = await get(db.db, "SELECT COUNT(*) AS total FROM emergency_events WHERE emergency_id LIKE 'EMG_SYNTHETIC_LOAD_%' AND event_type='emergency_created'");
    assert.equal(count.total, loadCount);
    assert.equal(events.total, loadCount);
    console.log(JSON.stringify({
      benchmark: 'synthetic SOS persistence smoke', events: loadCount, batchConcurrency: 20,
      elapsedMs: Math.round(elapsed), p95Ms: Math.round(latencies[Math.ceil(latencies.length * 0.95)-1]),
      eventLoopMaxMs: Math.round(loop.max / 1e6)
    }));

    await db.createConsistentBackup(backupPath);
    await db.close(); db = null;
    const snapshot = await open(backupPath);
    try {
      assert.equal((await get(snapshot, "SELECT COUNT(*) AS total FROM emergencies WHERE id LIKE 'EMG_SYNTHETIC_LOAD_%'")).total, loadCount);
      assert.equal((await get(snapshot, 'PRAGMA integrity_check')).integrity_check, 'ok');
    } finally { await close(snapshot); }
    db = new EmergencyDatabase();
    await db.schemaReady;
    assert.equal((await get(db.db, "SELECT COUNT(*) AS total FROM emergencies WHERE id LIKE 'EMG_SYNTHETIC_LOAD_%'")).total, loadCount);
    assert.equal((await db.getEmergencyById(id)).id, id);
    assert.equal(db.integrityCheckOk, true);
    console.log('PASS: aislamiento transaccional, ACK durable, rollback atómico, carga acotada, snapshot íntegro y reapertura');
  } finally {
    if (db) await db.close().catch(() => {});
    if (originalPath === undefined) delete process.env.SOSPY_DATABASE_PATH; else process.env.SOSPY_DATABASE_PATH = originalPath;
    if (originalBackups === undefined) delete process.env.SOSPY_MIGRATION_BACKUP_DIR; else process.env.SOSPY_MIGRATION_BACKUP_DIR = originalBackups;
    fs.rmSync(root, {recursive: true, force: true});
  }
}

main().catch(error => { console.error(error); process.exitCode = 1; });
