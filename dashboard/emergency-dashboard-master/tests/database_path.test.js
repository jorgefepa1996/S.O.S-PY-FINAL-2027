'use strict';

const assert = require('assert');
const fs = require('fs');
const os = require('os');
const path = require('path');
const sqlite3 = require('../sqlite_driver').verbose();
const { resolveDatabasePath, prepareDatabaseDirectory } = require('../database_path');
const EmergencyDatabase = require('../database');

function run(db, sql, params = []) {
  return new Promise((resolve, reject) => db.run(sql, params, function (error) {
    if (error) return reject(error);
    resolve(this);
  }));
}

function get(db, sql, params = []) {
  return new Promise((resolve, reject) => db.get(sql, params, (error, row) => error ? reject(error) : resolve(row)));
}

function close(database) {
  return new Promise((resolve, reject) => database.close(error => error ? reject(error) : resolve()));
}

async function createDatabaseWithForeignKeyViolation(databasePath) {
  const database = await new Promise((resolve, reject) => {
    let handle;
    handle = new sqlite3.Database(databasePath, error => error ? reject(error) : resolve(handle));
  });
  try {
    await run(database, 'PRAGMA foreign_keys = OFF');
    await run(database, 'CREATE TABLE fk_parent (id INTEGER PRIMARY KEY)');
    await run(database, 'CREATE TABLE fk_child (id INTEGER PRIMARY KEY, parent_id INTEGER REFERENCES fk_parent(id))');
    await run(database, 'INSERT INTO fk_child (id, parent_id) VALUES (1, 999)');
  } finally {
    await close(database);
  }
}

function serializedTransaction(database, id, delayMs = 10, shouldFail = false) {
  return database._runSerializedTransaction(() => new Promise((resolve, reject) => {
    database.db.run('BEGIN IMMEDIATE', (beginError) => {
      if (beginError) return reject(beginError);
      setTimeout(() => {
        if (shouldFail) {
          return database.db.run('ROLLBACK', (rollbackError) => {
            reject(rollbackError || new Error('fallo de transacción simulado'));
          });
        }
        database.db.run('INSERT INTO transaction_queue_probe (id) VALUES (?)', [id], (insertError) => {
          if (insertError) {
            return database.db.run('ROLLBACK', () => reject(insertError));
          }
          database.db.run('COMMIT', (commitError) => commitError ? reject(commitError) : resolve(id));
        });
      }, delayMs);
    });
  }));
}

async function testSharedTransactionQueue(database) {
  await run(database.db, 'CREATE TABLE transaction_queue_probe (id TEXT PRIMARY KEY)');
  const concurrent = await Promise.all([
    serializedTransaction(database, 'police-assignment'),
    serializedTransaction(database, 'police-transition'),
    serializedTransaction(database, 'evidence-upload')
  ]);
  assert.deepStrictEqual(concurrent, ['police-assignment', 'police-transition', 'evidence-upload']);

  const failureAndRecovery = await Promise.allSettled([
    serializedTransaction(database, 'simulated-failure', 5, true),
    serializedTransaction(database, 'after-failure')
  ]);
  assert.strictEqual(failureAndRecovery[0].status, 'rejected');
  assert.strictEqual(failureAndRecovery[1].status, 'fulfilled');
  const rows = await new Promise((resolve, reject) => database.db.all(
    'SELECT id FROM transaction_queue_probe ORDER BY rowid',
    [],
    (error, result) => error ? reject(error) : resolve(result)
  ));
  assert.deepStrictEqual(rows.map(row => row.id), [
    'police-assignment', 'police-transition', 'evidence-upload', 'after-failure'
  ]);
}

function testRejectSymlinkPathComponents(tempRoot) {
  const realAncestor = path.join(tempRoot, 'real-ancestor');
  fs.mkdirSync(realAncestor, { recursive: true });
  const ancestorLink = path.join(tempRoot, 'ancestor-link');
  fs.symlinkSync(realAncestor, ancestorLink, 'dir');

  const databaseThroughAncestorLink = path.join(
    ancestorLink,
    'level-one',
    'level-two',
    'emergencies.sqlite'
  );
  assert.throws(
    () => prepareDatabaseDirectory(databaseThroughAncestorLink),
    /directorio real|enlace simbólico/
  );
  assert.strictEqual(
    fs.existsSync(path.join(realAncestor, 'level-one')),
    false,
    'must reject an ancestral symlink before creating descendants'
  );

  const realDatabase = path.join(tempRoot, 'real-database.sqlite');
  fs.writeFileSync(realDatabase, 'not a database');
  const databaseLink = path.join(tempRoot, 'database-link.sqlite');
  fs.symlinkSync(realDatabase, databaseLink);
  assert.throws(
    () => prepareDatabaseDirectory(databaseLink),
    /archivo regular|enlace simbólico/
  );
}

async function main() {
  const tempRoot = fs.mkdtempSync(path.join(os.tmpdir(), 'sospy-sqlite-path-'));
  const previousDatabasePath = process.env.SOSPY_DATABASE_PATH;
  const previousMigrationBackupDir = process.env.SOSPY_MIGRATION_BACKUP_DIR;
  const configuredPath = path.join(tempRoot, 'persistent-data', 'emergencies.sqlite');
  const backupDirectory = path.join(tempRoot, 'migration-backups');
  let first;
  let second;
  let third;

  try {
    assert.strictEqual(resolveDatabasePath('', __dirname), path.join(__dirname, 'emergencies.db'));
    assert.strictEqual(resolveDatabasePath(configuredPath, __dirname), configuredPath);
    assert.throws(() => resolveDatabasePath('relative/emergencies.sqlite', __dirname), /ruta absoluta/);
    assert.throws(() => resolveDatabasePath(path.parse(configuredPath).root, __dirname), /identificar un archivo/);

    assert.strictEqual(prepareDatabaseDirectory(configuredPath), configuredPath);
    assert.strictEqual(fs.statSync(path.dirname(configuredPath)).mode & 0o777, 0o700);
    testRejectSymlinkPathComponents(tempRoot);

    process.env.SOSPY_DATABASE_PATH = configuredPath;
    process.env.SOSPY_MIGRATION_BACKUP_DIR = backupDirectory;

    first = new EmergencyDatabase();
    await first.schemaReady;
    await first.authReady;
    assert.strictEqual(first.dbPath, configuredPath);
    assert.strictEqual(first.integrityCheckOk, true, 'clean database passes integrity verification');
    assert.strictEqual(first.foreignKeyViolations, 0, 'clean database has no foreign key violations');
    await first.createEmergency({
      id: 'EMG_REINFORCEMENT_TEST',
      triggerType: 'manual',
      status: 'active',
      activatedAt: new Date().toISOString(),
      ownerUid: 'citizen-test-uid',
      userProfile: {},
      medicalProfile: {},
      contacts: [],
      comments: []
    });
    assert.strictEqual(await first.hasEmergencyEvent('evt-reinforcement-test'), false);
    const reinforcementAuditEvent = {
      id: 'evt-reinforcement-test',
      emergencyId: 'EMG_REINFORCEMENT_TEST',
      type: 'citizen_reinforcement_requested',
      actorType: 'citizen',
      actorId: 'citizen-test-uid',
      details: { notesCode: 'citizen_requested_additional_assistance', triggerType: 'shake' }
    };
    await first.recordEmergencyEvent(reinforcementAuditEvent);
    assert.strictEqual(await first.hasEmergencyEvent('evt-reinforcement-test'), true);
    await first.recordEmergencyEvent(reinforcementAuditEvent);
    const reinforcementEvents = await first.getEmergencyEvents('EMG_REINFORCEMENT_TEST');
    assert.strictEqual(
      reinforcementEvents.filter(event => event.id === 'evt-reinforcement-test').length,
      1,
      'retries with the same message ID must not duplicate the audit event'
    );
    await testSharedTransactionQueue(first);
    await run(first.db, 'CREATE TABLE IF NOT EXISTS persistence_probe (id TEXT PRIMARY KEY, value TEXT NOT NULL)');
    await run(first.db, 'INSERT INTO persistence_probe (id, value) VALUES (?, ?)', ['probe-1', 'survives restart']);
    // El cierre público espera transacciones pendientes y bloquea nuevas operaciones.
    let releaseQueuedTransaction;
    let queuedTransactionStarted;
    const queuedTransactionReady = new Promise(resolve => { queuedTransactionStarted = resolve; });
    const queuedTransaction = first._runSerializedTransaction(() => new Promise(resolve => {
      queuedTransactionStarted();
      releaseQueuedTransaction = resolve;
    }));
    await queuedTransactionReady;
    let publicCloseSettled = false;
    const publicClosePromise = first.close();
    assert.strictEqual(first.close(), publicClosePromise, 'concurrent close calls share one promise');
    const publicClose = publicClosePromise.then(() => { publicCloseSettled = true; });
    await new Promise(resolve => setImmediate(resolve));
    assert.strictEqual(publicCloseSettled, false, 'close must wait for queued transactions');
    await assert.rejects(
      first._runSerializedTransaction(() => Promise.resolve()),
      /se está cerrando|ya fue cerrada/
    );
    releaseQueuedTransaction();
    await Promise.all([queuedTransaction, publicClose]);
    assert.strictEqual(first.db, null, 'successful public close clears the connection');
    assert.strictEqual(await first.close(), undefined, 'repeated close after success is harmless');

    second = new EmergencyDatabase();
    await second.schemaReady;
    assert.strictEqual(second.dbPath, configuredPath);
    const row = await get(second.db, 'SELECT value FROM persistence_probe WHERE id = ?', ['probe-1']);
    assert.deepStrictEqual(row, { value: 'survives restart' });
    assert.strictEqual(fs.statSync(configuredPath).mode & 0o777, 0o600);
    assert(fs.readdirSync(backupDirectory).some(name => name.endsWith('.sqlite')), 'reopen must preserve pre-migration backup behavior');
    // El error del driver debe propagarse y permitir un reintento explícito.
    const nativeClose = second.db.close.bind(second.db);
    const expectedCloseError = new Error('close failure simulated');
    second.db.close = callback => callback(expectedCloseError);
    await assert.rejects(second.close(), error => error === expectedCloseError);
    assert(second.db, 'connection reference remains available after a failed close');
    second.db.close = nativeClose;
    await second.close();
    assert.strictEqual(second.db, null, 'retry closes the connection');

    // Una violación FK preexistente debe bloquear schemaReady durante el arranque.
    const corruptedDatabasePath = path.join(tempRoot, 'legacy-data', 'with-fk-violation.sqlite');
    const corruptedBackupDirectory = path.join(tempRoot, 'legacy-backups');
    await fs.promises.mkdir(path.dirname(corruptedDatabasePath), { recursive: true });
    await createDatabaseWithForeignKeyViolation(corruptedDatabasePath);
    process.env.SOSPY_DATABASE_PATH = corruptedDatabasePath;
    process.env.SOSPY_MIGRATION_BACKUP_DIR = corruptedBackupDirectory;
    third = new EmergencyDatabase();
    const authReadyRejection = assert.rejects(
      third.authReady,
      error => error && error.code === 'SQLITE_FOREIGN_KEY_CHECK_FAILED' && /1 violación/.test(error.message)
    );
    await assert.rejects(
      third.schemaReady,
      error => error && error.code === 'SQLITE_FOREIGN_KEY_CHECK_FAILED' && /1 violación/.test(error.message)
    );
    await authReadyRejection;
    assert.strictEqual(third.integrityCheckOk, false, 'FK violation must never mark integrity as successful');
    assert.strictEqual(third.foreignKeyViolations, 1, 'FK violation count is retained for diagnosis');

    console.log('database_path.test.js: PASS');
  } finally {
    if (first && first.db) await first.close().catch(() => {});
    if (second && second.db) await second.close().catch(() => {});
    if (third && third.db) await third.close().catch(() => {});
    if (previousDatabasePath === undefined) delete process.env.SOSPY_DATABASE_PATH;
    else process.env.SOSPY_DATABASE_PATH = previousDatabasePath;
    if (previousMigrationBackupDir === undefined) delete process.env.SOSPY_MIGRATION_BACKUP_DIR;
    else process.env.SOSPY_MIGRATION_BACKUP_DIR = previousMigrationBackupDir;
    fs.rmSync(tempRoot, { recursive: true, force: true });
  }
}

main().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
