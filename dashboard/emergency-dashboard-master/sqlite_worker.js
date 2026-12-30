'use strict';

const { parentPort, workerData } = require('node:worker_threads');
const LibsqlDatabase = require('libsql');

function encodeError(error) {
  const code = error?.code;
  return {
    message: error?.message || String(error),
    code: /^SQLITE_CONSTRAINT_/.test(code || '') ? 'SQLITE_CONSTRAINT' : code,
    extendedCode: code,
    errno: Number.isInteger(error?.rawCode) ? error.rawCode & 255 : undefined,
  };
}
function cleanRow(row) {
  if (!row) return row;
  const {_metadata, ...columns} = row;
  return columns;
}
let db;
let configError;
try {
  db = new LibsqlDatabase(workerData.filename);
  parentPort.postMessage({ready: true});
} catch (error) {
  parentPort.postMessage({ready: false, error: encodeError(error)});
  parentPort.close();
}
if (db) parentPort.on('message', ({id, op, sql, params, value}) => {
  try {
    if (configError && op !== 'close') throw configError;
    let result;
    switch (op) {
      case 'configure':
        try { db.exec('PRAGMA busy_timeout = ' + value); }
        catch (error) { configError = error; throw error; }
        break;
      case 'run': {
        const info = db.prepare(sql).run(...params.map(p => p instanceof Uint8Array ? Buffer.from(p) : p));
        result = {lastID: Number(info.lastInsertRowid || 0), changes: Number(info.changes ?? info.rowsAffected ?? 0)};
        break;
      }
      case 'get':
        result = cleanRow(db.prepare(sql).get(...params.map(p => p instanceof Uint8Array ? Buffer.from(p) : p)));
        break;
      case 'all':
        result = db.prepare(sql).all(...params.map(p => p instanceof Uint8Array ? Buffer.from(p) : p)).map(cleanRow);
        break;
      case 'exec':
        db.exec(sql);
        break;
      case 'close':
        db.close();
        db = null;
        parentPort.postMessage({id, result: null});
        parentPort.close();
        return;
      default:
        throw new Error('Operación SQLite no admitida');
    }
    parentPort.postMessage({id, result});
  } catch (error) {
    parentPort.postMessage({id, error: encodeError(error)});
  }
});
