'use strict';

const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { DatabaseSync } = require('node:sqlite');
const { Database } = require('../sqlite_driver');

const open = filename => new Promise((resolve, reject) => {
  let db;
  db = new Database(filename, error => error ? reject(error) : resolve(db));
});
const run = (db, sql, params = []) => new Promise((resolve, reject) =>
  db.run(sql, params, function(error) { if (error) reject(error); else resolve({lastID:this.lastID,changes:this.changes}); }));
const get = (db, sql, params = []) => new Promise((resolve, reject) => db.get(sql, params, (err, row) => err ? reject(err) : resolve(row)));
const close = db => new Promise((resolve, reject) => db.close(err => err ? reject(err) : resolve()));
const delay = ms => new Promise(resolve => setTimeout(resolve, ms));

async function main() {
  assert.throws(() => new Database('libsql://invalid.example'), /locales/);
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'sospy-worker-sqlite-'));
  const file = path.join(root, 'legacy.sqlite');
  // Independent SQLite implementation produces an existing file, including a
  // BLOB and a uniqueness constraint, without using the new driver.
  const legacy = new DatabaseSync(file);
  legacy.exec('CREATE TABLE records (id INTEGER PRIMARY KEY, name TEXT UNIQUE, data BLOB)');
  legacy.prepare('INSERT INTO records (name,data) VALUES (?,?)').run('legacy', Buffer.from([0,1,255]));
  legacy.close();

  let first, second;
  try {
    first = await open(file);
    first.configure('busyTimeout', 2500);
    const legacyRow = await get(first, "SELECT name,data FROM records WHERE name='legacy'");
    assert.equal(legacyRow.name, 'legacy');
    assert.deepEqual(legacyRow.data, Buffer.from([0,1,255]));
    const insertion = await run(first, 'INSERT INTO records (name,data) VALUES (?,?)', ['new',Buffer.from([2])]);
    assert.deepEqual(insertion, {lastID:2, changes:1});
    await assert.rejects(run(first, 'INSERT INTO records (name) VALUES (?)', ['legacy']),
      error => error.code === 'SQLITE_CONSTRAINT');
    second = await open(file);
    second.configure('busyTimeout', 2500);
    await run(first, 'BEGIN IMMEDIATE');
    let timerRan = false;
    let secondSettled = false;
    const waiting = run(second, 'INSERT INTO records (name) VALUES (?)', ['contended'])
      .then(value => { secondSettled = true; return value; }, error => { secondSettled = true; throw error; });
    try {
      // A blocked SQLite writer runs in its worker. The event loop continues
      // serving timers and can release the other connection's transaction.
      await delay(100);
      timerRan = true;
      assert.equal(secondSettled, false, 'the contending write must wait while the first write lock is held');
    } finally { await run(first, 'COMMIT'); }
    assert.equal((await waiting).changes, 1);
    assert.equal(timerRan, true);

    await close(first); first = null;
    await close(second); second = null;
    // A standard SQLite reader must still recognize the resulting file.
    const reopened = new DatabaseSync(file, {readOnly:true});
    try {
      assert.equal(reopened.prepare('SELECT COUNT(*) AS n FROM records').get().n, 3);
      assert.equal(reopened.prepare('PRAGMA integrity_check').get().integrity_check, 'ok');
    } finally { reopened.close(); }

    const broken = await open(':memory:');
    await broken._worker.terminate();
    await assert.rejects(get(broken, 'SELECT 1'), /terminó inesperadamente|cerrada/);
    await close(broken);
    console.log('PASS: archivo SQLite anterior, BLOB, códigos de restricción, espera de lock fuera del event loop, reapertura y fallo de worker');
  } finally {
    if (first) await close(first).catch(() => {});
    if (second) await close(second).catch(() => {});
    fs.rmSync(root, {recursive:true,force:true});
  }
}
main().catch(error => { console.error(error); process.exitCode = 1; });
