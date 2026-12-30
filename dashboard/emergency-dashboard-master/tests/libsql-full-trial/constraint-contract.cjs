'use strict';
const assert = require('node:assert/strict');
const sqlite3 = require('sqlite3').verbose();

async function main() {
  const db = new sqlite3.Database(':memory:');
  const run = (sql, params = []) => new Promise((resolve, reject) => {
    db.run(sql, params, function(error) {
      if (error) reject(error);
      else resolve({lastID: this.lastID, changes: this.changes});
    });
  });
  const get = (sql) => new Promise((resolve, reject) => db.get(sql, (e, row) => e ? reject(e) : resolve(row)));
  try {
    await run('CREATE TABLE items (id INTEGER PRIMARY KEY, reference TEXT UNIQUE)');
    const result = await run('INSERT INTO items (reference) VALUES (?)', ['synthetic']);
    assert.deepEqual(result, {lastID: 1, changes: 1});
    await assert.rejects(run('INSERT INTO items (reference) VALUES (?)', ['synthetic']),
      error => error.code === 'SQLITE_CONSTRAINT');
    assert.deepEqual(await get('SELECT COUNT(*) AS total FROM items'), {total: 1});
    console.log('PASS: constraint primary code, lastID/changes and preserved data');
  } finally {
    await new Promise((resolve, reject) => db.close(e => e ? reject(e) : resolve()));
  }
}
main().catch(error => { console.error(error); process.exitCode = 1; });
