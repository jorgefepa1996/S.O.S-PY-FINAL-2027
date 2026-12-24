'use strict';

const assert = require('assert');
const fs = require('fs');
const os = require('os');
const path = require('path');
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

async function main() {
  const tempRoot = fs.mkdtempSync(path.join(os.tmpdir(), 'sospy-sqlite-path-'));
  const previousDatabasePath = process.env.SOSPY_DATABASE_PATH;
  const previousMigrationBackupDir = process.env.SOSPY_MIGRATION_BACKUP_DIR;
  const configuredPath = path.join(tempRoot, 'persistent-data', 'emergencies.sqlite');
  const backupDirectory = path.join(tempRoot, 'migration-backups');
  let first;
  let second;

  try {
    assert.strictEqual(resolveDatabasePath('', __dirname), path.join(__dirname, 'emergencies.db'));
    assert.strictEqual(resolveDatabasePath(configuredPath, __dirname), configuredPath);
    assert.throws(() => resolveDatabasePath('relative/emergencies.sqlite', __dirname), /ruta absoluta/);
    assert.throws(() => resolveDatabasePath(path.parse(configuredPath).root, __dirname), /identificar un archivo/);

    assert.strictEqual(prepareDatabaseDirectory(configuredPath), configuredPath);
    assert.strictEqual(fs.statSync(path.dirname(configuredPath)).mode & 0o777, 0o700);

    process.env.SOSPY_DATABASE_PATH = configuredPath;
    process.env.SOSPY_MIGRATION_BACKUP_DIR = backupDirectory;

    first = new EmergencyDatabase();
    await first.schemaReady;
    assert.strictEqual(first.dbPath, configuredPath);
    await run(first.db, 'CREATE TABLE IF NOT EXISTS persistence_probe (id TEXT PRIMARY KEY, value TEXT NOT NULL)');
    await run(first.db, 'INSERT INTO persistence_probe (id, value) VALUES (?, ?)', ['probe-1', 'survives restart']);
    await close(first.db);
    first.db = null;

    second = new EmergencyDatabase();
    await second.schemaReady;
    assert.strictEqual(second.dbPath, configuredPath);
    const row = await get(second.db, 'SELECT value FROM persistence_probe WHERE id = ?', ['probe-1']);
    assert.deepStrictEqual(row, { value: 'survives restart' });
    assert.strictEqual(fs.statSync(configuredPath).mode & 0o777, 0o600);
    assert(fs.readdirSync(backupDirectory).some(name => name.endsWith('.sqlite')), 'reopen must preserve pre-migration backup behavior');
    await close(second.db);
    second.db = null;

    console.log('database_path.test.js: PASS');
  } finally {
    if (first && first.db) await close(first.db).catch(() => {});
    if (second && second.db) await close(second.db).catch(() => {});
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
