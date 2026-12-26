'use strict';

const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const sqlite3 = require('sqlite3').verbose();

function open(filename) {
  return new Promise((resolve, reject) => {
    const db = new sqlite3.Database(filename, (error) => error ? reject(error) : resolve(db));
  });
}

function run(db, sql, params = []) {
  return new Promise((resolve, reject) => {
    db.run(sql, params, function (error) {
      if (error) return reject(error);
      resolve({ lastID: this.lastID, changes: this.changes });
    });
  });
}

function get(db, sql, params = []) {
  return new Promise((resolve, reject) => {
    db.get(sql, params, (error, row) => error ? reject(error) : resolve(row));
  });
}

function close(db) {
  return new Promise((resolve, reject) => db.close((error) => error ? reject(error) : resolve()));
}

async function main() {
  const directory = fs.mkdtempSync(path.join(os.tmpdir(), 'sospy-libsql-contract-'));
  const sourcePath = path.join(directory, 'source.sqlite');
  const backupPath = path.join(directory, 'recovery.sqlite');
  let db;

  try {
    db = await open(sourcePath);
    await run(db, 'CREATE TABLE contract_records (id INTEGER PRIMARY KEY AUTOINCREMENT, value TEXT NOT NULL)');
    const inserted = await run(db, 'INSERT INTO contract_records(value) VALUES (?)', ['initial']);
    assert.equal(inserted.lastID, 1, 'INSERT callback this.lastID must expose inserted row id');
    assert.equal(inserted.changes, 1, 'INSERT callback this.changes must be 1');

    const updated = await run(db, 'UPDATE contract_records SET value = ? WHERE id = ?', ['updated', inserted.lastID]);
    assert.equal(updated.changes, 1, 'UPDATE callback this.changes must report affected rows');
    const deleted = await run(db, 'DELETE FROM contract_records WHERE id = ?', [9999]);
    assert.equal(deleted.changes, 0, 'DELETE callback this.changes must be zero when no row matches');

    await run(db, 'BEGIN IMMEDIATE');
    await run(db, 'INSERT INTO contract_records(value) VALUES (?)', ['must-rollback']);
    await run(db, 'ROLLBACK');
    assert.equal(await get(db, 'SELECT COUNT(*) AS count FROM contract_records WHERE value = ?', ['must-rollback']).then(row => row.count), 0,
      'ROLLBACK must discard writes in the active transaction');

    await run(db, 'BEGIN IMMEDIATE');
    await run(db, 'INSERT INTO contract_records(value) VALUES (?)', ['committed']);
    await run(db, 'COMMIT');
    assert.equal(await get(db, 'SELECT COUNT(*) AS count FROM contract_records WHERE value = ?', ['committed']).then(row => row.count), 1,
      'COMMIT must persist writes');

    await run(db, 'VACUUM INTO ?', [backupPath]);
    assert.ok(fs.statSync(backupPath).size > 0, 'VACUUM INTO must create a non-empty backup');
    await close(db);
    db = null;

    const restored = await open(backupPath);
    const rows = await new Promise((resolve, reject) => {
      restored.all('SELECT id, value FROM contract_records ORDER BY id', [], (error, result) => error ? reject(error) : resolve(result));
    });
    assert.deepEqual(rows.map(row => row.value), ['updated', 'committed'],
      'restored backup must preserve committed rows and exclude rolled-back rows');
    const integrity = await get(restored, 'PRAGMA integrity_check');
    assert.equal(Object.values(integrity)[0], 'ok', 'restored backup must pass integrity_check');
    await close(restored);

    console.log('libsql extended contract: PASS (lastID/changes, commit/rollback, VACUUM INTO, restore, integrity_check)');
  } finally {
    if (db) await close(db).catch(() => {});
    fs.rmSync(directory, { recursive: true, force: true });
  }
}

main().catch(error => {
  console.error('libsql extended contract: FAIL');
  console.error(error);
  process.exitCode = 1;
});
