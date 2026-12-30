'use strict';

// Test-only sqlite3 callback adapter over libsql's local synchronous API.
// This file is injected with NODE_PATH by the isolated CI workflow; it is not
// an application dependency and must never be promoted without contract review.
const libsqlPath = process.env.LIBSQL_MODULE_PATH;
if (!libsqlPath) throw new Error('LIBSQL_MODULE_PATH is required for the isolated libsql contract test');

const loaded = require(libsqlPath);
const LibsqlDatabase = loaded.default || loaded;

function normalize(params, callback) {
  if (typeof params === 'function') return { params: [], callback: params };
  if (params === undefined || params === null) return { params: [], callback };
  return { params: Array.isArray(params) ? params : [params], callback };
}

function cleanRow(row) {
  if (!row || typeof row !== 'object') return row;
  const { _metadata, ...columns } = row;
  return columns;
}

function invoke(callback, error, context, args = []) {
  // libsql exposes extended SQLite errors; sqlite3 consumers rely on
  // the primary constraint code (e.g. evidence idempotency conflicts).
  if (error && /^SQLITE_CONSTRAINT_/.test(error.code || '')) {
    const original = error;
    error = new Error(original.message, { cause: original });
    error.code = 'SQLITE_CONSTRAINT';
    error.errno = 19;
    error.extendedCode = original.code;
  }
  if (typeof callback !== 'function') {
    if (error) throw error;
    return;
  }
  setImmediate(() => callback.apply(context, [error || null, ...args]));
}

class Database {
  constructor(filename, callback) {
    try {
      this.native = new LibsqlDatabase(filename);
      this.openError = null;
    } catch (error) {
      this.native = null;
      this.openError = error;
    }
    if (typeof callback === 'function') {
      setImmediate(() => callback(this.openError));
    } else if (this.openError) {
      throw this.openError;
    }
  }

  configure(option, value) {
    if (!this.native) throw this.openError || new Error('Database is not open');
    if (option !== 'busyTimeout') throw new Error('Unsupported sqlite3 configure option: ' + option);
    const timeout = Number(value);
    if (!Number.isInteger(timeout) || timeout < 0) throw new TypeError('busyTimeout must be a non-negative integer');
    this.native.exec('PRAGMA busy_timeout = ' + timeout);
  }

  run(sql, params, callback) {
    const parsed = normalize(params, callback);
    try {
      if (!this.native) throw this.openError || new Error('Database is not open');
      const result = this.native.prepare(sql).run(...parsed.params);
      const context = {
        lastID: Number(result.lastInsertRowid || 0),
        changes: Number(result.changes ?? result.rowsAffected ?? 0)
      };
      invoke(parsed.callback, null, context);
    } catch (error) {
      invoke(parsed.callback, error, null);
    }
    return this;
  }

  get(sql, params, callback) {
    const parsed = normalize(params, callback);
    try {
      if (!this.native) throw this.openError || new Error('Database is not open');
      const row = this.native.prepare(sql).get(...parsed.params);
      invoke(parsed.callback, null, this, [cleanRow(row)]);
    } catch (error) {
      invoke(parsed.callback, error, this, [undefined]);
    }
    return this;
  }

  all(sql, params, callback) {
    const parsed = normalize(params, callback);
    try {
      if (!this.native) throw this.openError || new Error('Database is not open');
      const rows = this.native.prepare(sql).all(...parsed.params).map(cleanRow);
      invoke(parsed.callback, null, this, [rows]);
    } catch (error) {
      invoke(parsed.callback, error, this, [[]]);
    }
    return this;
  }

  exec(sql, callback) {
    try {
      if (!this.native) throw this.openError || new Error('Database is not open');
      this.native.exec(sql);
      invoke(callback, null, this);
    } catch (error) {
      invoke(callback, error, this);
    }
    return this;
  }

  close(callback) {
    try {
      if (this.native) {
        this.native.close();
        this.native = null;
      }
      invoke(callback, null, this);
    } catch (error) {
      invoke(callback, error, this);
    }
  }
}

module.exports = { Database, verbose: () => module.exports };
