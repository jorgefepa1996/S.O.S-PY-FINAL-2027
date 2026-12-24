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

function prepareDatabaseDirectory(databasePath) {
  if (typeof databasePath !== 'string' || !path.isAbsolute(databasePath)) {
    throw new TypeError('La ruta de SQLite debe ser absoluta');
  }

  const directory = path.dirname(databasePath);
  fs.mkdirSync(directory, { recursive: true, mode: 0o700 });
  const directoryStat = fs.lstatSync(directory);
  if (!directoryStat.isDirectory() || directoryStat.isSymbolicLink()) {
    throw new Error('El directorio de SQLite debe ser un directorio real, no un enlace simbólico');
  }
  fs.chmodSync(directory, 0o700);

  try {
    const databaseStat = fs.lstatSync(databasePath);
    if (!databaseStat.isFile() || databaseStat.isSymbolicLink()) {
      throw new Error('El archivo SQLite existente debe ser un archivo regular, no un enlace simbólico');
    }
  } catch (error) {
    if (error.code !== 'ENOENT') throw error;
  }

  return databasePath;
}

module.exports = { resolveDatabasePath, prepareDatabaseDirectory };
