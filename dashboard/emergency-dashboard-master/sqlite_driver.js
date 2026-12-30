'use strict';

const { Worker } = require('node:worker_threads');
const { EventEmitter } = require('node:events');
const path = require('node:path');

function asError(value) {
  if (value instanceof Error) return value;
  const error = new Error(value?.message || 'Conexión SQLite no disponible');
  for (const key of ['code', 'errno', 'extendedCode']) {
    if (value?.[key] !== undefined) error[key] = value[key];
  }
  return error;
}
function localFilename(filename) {
  if (typeof filename !== 'string' || !filename || filename.includes('\0')) throw new TypeError('Archivo SQLite inválido');
  if (filename === ':memory:') return filename;
  // libsql also supports remote URL connections; this adapter never does.
  if (/^[a-z][a-z0-9+.-]*:/i.test(filename) && !path.isAbsolute(filename)) throw new Error('Solo se permiten archivos SQLite locales');
  return path.resolve(filename);
}
function normalize(params, callback) {
  if (typeof params === 'function') return {params: [], callback: params};
  return {params: params == null ? [] : Array.isArray(params) ? params : [params], callback};
}
function restoreBuffers(row) {
  if (row === undefined || row === null) return row;
  return Object.fromEntries(Object.entries(row).map(([key, val]) => [key, val instanceof Uint8Array ? Buffer.from(val) : val]));
}

class Database extends EventEmitter {
  constructor(filename, callback) {
    super();
    this._pending = new Map();
    this._serial = 0;
    this._ready = false;
    this._failure = null;
    this._closed = false;
    this._closing = false;
    this._closeCallbacks = [];
    this._openCallback = callback;
    this._worker = new Worker(path.join(__dirname, 'sqlite_worker.js'), {workerData: {filename: localFilename(filename)}});
    this._worker.on('message', message => this._onMessage(message));
    this._worker.on('error', error => this._fail(error));
    this._worker.on('exit', code => {
      if (!this._closed && !this._failure) this._fail(new Error('El hilo SQLite terminó inesperadamente (código ' + code + ')'));
    });
  }

  _notify(callback, context, ...args) {
    if (typeof callback === 'function') callback.apply(context, args);
    else if (args[0]) this.emit('error', args[0]);
  }

  _onMessage(message) {
    if (Object.prototype.hasOwnProperty.call(message, 'ready')) {
      const callback = this._openCallback;
      this._openCallback = null;
      if (!message.ready) {
        this._failure = asError(message.error);
        this._closed = true;
        this._notify(callback, this, this._failure);
        for (const pending of this._pending.values()) pending(this._failure);
        this._pending.clear();
      } else {
        this._ready = true;
        this._notify(callback, this, null);
      }
      return;
    }
    const pending = this._pending.get(message.id);
    if (!pending) return;
    this._pending.delete(message.id);
    pending(message.error ? asError(message.error) : null, message.result);
  }

  _fail(error) {
    if (this._failure || this._closed) return;
    this._failure = asError(error);
    this._closed = true;
    const callback = this._openCallback;
    this._openCallback = null;
    if (!this._ready) this._notify(callback, this, this._failure);
    const pending = [...this._pending.values()];
    this._pending.clear();
    for (const cb of pending) cb(this._failure);
  }

  _send(op, payload, callback) {
    if (this._failure || this._closed || (this._closing && op !== 'close')) {
      queueMicrotask(() => callback(this._failure || new Error('La conexión SQLite está cerrada')));
      return;
    }
    const id = ++this._serial;
    this._pending.set(id, callback);
    try { this._worker.postMessage({id, op, ...payload}); }
    catch (error) { this._pending.delete(id); queueMicrotask(() => callback(error)); }
  }

  configure(option, value) {
    if (option !== 'busyTimeout' || !Number.isInteger(value) || value < 0 || value > 60000) throw new TypeError('Configuración SQLite no admitida');
    this._send('configure', {value}, error => {
      if (error) {
        // Following worker operations fail closed after a configuration error.
        this._fail(error);
        this._worker.terminate().catch(() => {});
      }
    });
  }

  run(sql, params, callback) {
    const args = normalize(params, callback);
    this._send('run', {sql, params: args.params}, (error, result) => this._notify(args.callback, result || {}, error));
    return this;
  }

  get(sql, params, callback) {
    const args = normalize(params, callback);
    this._send('get', {sql, params: args.params}, (error, result) => this._notify(args.callback, this, error, restoreBuffers(result)));
    return this;
  }

  all(sql, params, callback) {
    const args = normalize(params, callback);
    this._send('all', {sql, params: args.params}, (error, rows) => this._notify(args.callback, this, error, (rows || []).map(restoreBuffers)));
    return this;
  }

  exec(sql, callback) {
    this._send('exec', {sql}, error => this._notify(callback, this, error));
    return this;
  }

  close(callback) {
    if (this._closed) { queueMicrotask(() => this._notify(callback, this, null)); return this; }
    this._closeCallbacks.push(callback);
    if (this._closing) return this;
    this._closing = true;
    this._send('close', {}, error => {
      this._closing = false;
      if (!error || this._failure) this._closed = true;
      const callbacks = this._closeCallbacks.splice(0);
      for (const cb of callbacks) this._notify(cb, this, error);
    });
    return this;
  }
}
module.exports = {Database, verbose: () => module.exports};
