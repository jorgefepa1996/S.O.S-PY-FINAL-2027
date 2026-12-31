'use strict';
const fs = require('fs');
const crypto = require('crypto');
const { Transform } = require('stream');
const { pipeline } = require('stream/promises');

async function streamEvidenceToFile(readable, destinationPath, maxBytes = 100 * 1024 * 1024) {
  const hash = crypto.createHash('sha256');
  let sizeBytes = 0;
  const limiter = new Transform({
    transform(chunk, _encoding, callback) {
      sizeBytes += chunk.length;
      if (sizeBytes > maxBytes) {
        const error = new Error('El archivo supera el tamaño máximo permitido');
        error.code = 'LIMIT_FILE_SIZE';
        callback(error);
        return;
      }
      hash.update(chunk);
      callback(null, chunk);
    }
  });
  try {
    await pipeline(readable, limiter, fs.createWriteStream(destinationPath, { flags:'wx', mode:0o600 }));
    return { sizeBytes, sha256:hash.digest('hex') };
  } catch (error) {
    try { await fs.promises.unlink(destinationPath); } catch (_) {}
    throw error;
  }
}

module.exports = { streamEvidenceToFile };
