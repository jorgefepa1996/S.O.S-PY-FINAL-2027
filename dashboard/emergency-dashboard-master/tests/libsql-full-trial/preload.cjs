'use strict';
// ONLY for this isolated contract trial. Production never loads this file.
if (process.env.SOSPY_LIBSQL_TRIAL !== '1') {
  throw new Error('Explicit libsql trial flag required');
}
const Module = require('node:module');
const load = Module._load;
const adapter = require('./adapter.cjs');
Module._load = function(request, ...rest) {
  if (request === 'sqlite3') return adapter;
  return load.call(this, request, ...rest);
};
