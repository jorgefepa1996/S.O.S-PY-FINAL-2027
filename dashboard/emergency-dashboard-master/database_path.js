'use strict';

const fs = require('fs');
const path = require('path');

function resolveDatabasePath(configuredPath, baseDirectory) {
  if (typeof baseDirectory !== 'string' || !path.isAbsolute(baseDirectory)) {
    throw new TypeError('El directorio base de SQLite debe ser una ruta absoluta');
  }

  if (configuredPath === undefined || configuredPath === null || configuredPath === '') {
    return path.join(baseDirectory, 'emergencies.db');
  }
  if (typeof configuredPath !== 'string' || configuredPath.trim() !== configuredPath) {
    throw new TypeError('SOSPY_DATABASE_PATH debe ser una ruta absoluta sin espacios externos');
  }
  if (!path.isAbsolute(configuredPath)) {
    throw new Error('SOSPY_DATABASE_PATH debe ser una ruta absoluta dentro del volumen persistente');
  }

  const resolvedPath = path.resolve(configuredPath);
  if (resolvedPath === path.parse(resolvedPath).root) {
    throw new Error('SOSPY_DATABASE_PATH debe identificar un archivo, no la raíz del sistema');
  }
  return resolvedPath;
}

function assertRealDirectory(directoryPath) {
  const stat = fs.lstatSync(directoryPath);
  if (stat.isSymbolicLink() || !stat.isDirectory()) {
    throw new Error('Cada componente de la ruta SQLite debe ser un directorio real, no un enlace simbólico');
  }
}

function ensureDirectoryChain(directoryPath) {
  const resolvedDirectory = path.resolve(directoryPath);
  const root = path.parse(resolvedDirectory).root;
  let current = root;

  // Walk from the filesystem root: recursive mkdir alone may follow an
  // existing symlink in any ancestor before the final directory is checked.
  assertRealDirectory(root);
  const segments = path.relative(root, resolvedDirectory).split(path.sep).filter(Boolean);

  for (const segment of segments) {
    current = path.join(current, segment);
    try {
      assertRealDirectory(current);
    } catch (error) {
      if (error.code !== 'ENOENT') throw error;
      try {
        fs.mkdirSync(current, { mode: 0o700 });
      } catch (mkdirError) {
        // Another process may have created the directory; validate its type
        // below rather than assuming the concurrent creation was safe.
        if (mkdirError.code !== 'EEXIST') throw mkdirError;
      }
      assertRealDirectory(current);
    }
  }

  return resolvedDirectory;
}

function prepareDatabaseDirectory(databasePath) {
  if (typeof databasePath !== 'string' || !path.isAbsolute(databasePath)) {
    throw new TypeError('La ruta de SQLite debe ser absoluta');
  }

  const resolvedDatabasePath = path.resolve(databasePath);
  if (resolvedDatabasePath === path.parse(resolvedDatabasePath).root) {
    throw new Error('La ruta de SQLite debe identificar un archivo, no la raíz del sistema');
  }

  const directory = ensureDirectoryChain(path.dirname(resolvedDatabasePath));
  fs.chmodSync(directory, 0o700);

  try {
    const databaseStat = fs.lstatSync(resolvedDatabasePath);
    if (!databaseStat.isFile() || databaseStat.isSymbolicLink()) {
      throw new Error('El archivo SQLite existente debe ser un archivo regular, no un enlace simbólico');
    }
  } catch (error) {
    if (error.code !== 'ENOENT') throw error;
  }

  return resolvedDatabasePath;
}

module.exports = { resolveDatabasePath, prepareDatabaseDirectory };
