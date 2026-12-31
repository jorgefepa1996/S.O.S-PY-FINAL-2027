'use strict';
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

async function ensurePrivateDirectory(directory) {
  const resolved = path.resolve(directory);
  await fs.promises.mkdir(resolved, { recursive:true, mode:0o700 });
  const stat = await fs.promises.lstat(resolved);
  if (!stat.isDirectory() || stat.isSymbolicLink()) throw new Error('Se requiere un directorio real, no un enlace simbólico');
  await fs.promises.chmod(resolved, 0o700);
  return resolved;
}

function sha256File(filePath) {
  return new Promise((resolve, reject) => {
    const hash = crypto.createHash('sha256');
    const stream = fs.createReadStream(filePath);
    stream.on('data', chunk => hash.update(chunk));
    stream.on('error', reject);
    stream.on('end', () => resolve(hash.digest('hex')));
  });
}

async function copyEvidenceTree(sourceDirectory, backupDirectory, snapshotId) {
  const sourceResolved = path.resolve(sourceDirectory);
  const backupResolved = path.resolve(backupDirectory);
  if (sourceResolved === backupResolved || sourceResolved.startsWith(backupResolved + path.sep) || backupResolved.startsWith(sourceResolved + path.sep)) {
    throw new Error('El volumen de respaldo de evidencias debe estar separado del volumen original');
  }
  const sourceRoot = await ensurePrivateDirectory(sourceResolved);
  const backupRoot = await ensurePrivateDirectory(backupResolved);
  if (!/^sospy_evidence_[0-9TZ-]+$/.test(snapshotId)) throw new Error('Identificador de snapshot inválido');
  const snapshotPath = path.join(backupRoot, snapshotId);
  await fs.promises.mkdir(snapshotPath, { recursive:false, mode:0o700 });
  const files = [];
  let totalBytes = 0;

  async function walk(source, target, relativeDirectory = '') {
    const entries = await fs.promises.readdir(source, { withFileTypes:true });
    for (const entry of entries) {
      const sourcePath = path.join(source, entry.name);
      const targetPath = path.join(target, entry.name);
      const relativePath = path.posix.join(relativeDirectory.split(path.sep).join(path.posix.sep), entry.name);
      const stat = await fs.promises.lstat(sourcePath);
      if (stat.isSymbolicLink()) throw new Error(`No se permiten enlaces simbólicos en evidencias: ${relativePath}`);
      if (stat.isDirectory()) {
        await fs.promises.mkdir(targetPath, { recursive:false, mode:0o700 });
        await walk(sourcePath, targetPath, relativePath);
      } else if (stat.isFile()) {
        if (entry.name.endsWith('.uploading')) continue;
        await fs.promises.copyFile(sourcePath, targetPath, fs.constants.COPYFILE_EXCL);
        await fs.promises.chmod(targetPath, 0o600);
        const copiedStat = await fs.promises.stat(targetPath);
        if (copiedStat.size !== stat.size) throw new Error(`Tamaño inconsistente al copiar ${relativePath}`);
        const sha256 = await sha256File(targetPath);
        files.push({ path:relativePath, sizeBytes:copiedStat.size, sha256 });
        totalBytes += copiedStat.size;
      } else {
        throw new Error(`Tipo de archivo no permitido en evidencias: ${relativePath}`);
      }
    }
  }

  try {
    await walk(sourceRoot, snapshotPath);
    const manifest = { snapshotId, createdAt:new Date().toISOString(), fileCount:files.length, totalBytes, files };
    const manifestPath = path.join(snapshotPath, 'manifest.json');
    await fs.promises.writeFile(manifestPath, JSON.stringify(manifest, null, 2), { flag:'wx', mode:0o600 });
    await fs.promises.chmod(manifestPath, 0o600);
    return { snapshotId, snapshotPath, createdAt:manifest.createdAt, fileCount:files.length, totalBytes };
  } catch (error) {
    await fs.promises.rm(snapshotPath, { recursive:true, force:true });
    throw error;
  }
}

async function listEvidenceSnapshots(backupDirectory) {
  const backupRoot = await ensurePrivateDirectory(backupDirectory);
  const entries = await fs.promises.readdir(backupRoot, { withFileTypes:true });
  const snapshots = [];
  for (const entry of entries) {
    if (!entry.isDirectory() || !/^sospy_evidence_[0-9TZ-]+$/.test(entry.name)) continue;
    const folder = path.join(backupRoot, entry.name);
    const folderStat = await fs.promises.lstat(folder);
    if (folderStat.isSymbolicLink()) continue;
    try {
      const manifest = JSON.parse(await fs.promises.readFile(path.join(folder, 'manifest.json'), 'utf8'));
      if (manifest.snapshotId !== entry.name || !Array.isArray(manifest.files)) continue;
      snapshots.push({ snapshotId:entry.name, createdAt:manifest.createdAt, fileCount:manifest.fileCount, totalBytes:manifest.totalBytes });
    } catch (_) {}
  }
  snapshots.sort((a,b)=>Date.parse(b.createdAt)-Date.parse(a.createdAt));
  return snapshots;
}

async function pruneEvidenceSnapshots(backupDirectory, retentionDays) {
  const backupRoot = await ensurePrivateDirectory(backupDirectory);
  const snapshots = await listEvidenceSnapshots(backupRoot);
  const cutoff = Date.now() - Math.max(1, Math.min(365, Number(retentionDays) || 30)) * 24 * 60 * 60 * 1000;
  const deleted = [];
  for (const snapshot of snapshots.slice(1)) {
    if (Date.parse(snapshot.createdAt) >= cutoff) continue;
    const target = path.join(backupRoot, snapshot.snapshotId);
    const stat = await fs.promises.lstat(target);
    if (stat.isDirectory() && !stat.isSymbolicLink()) { await fs.promises.rm(target, { recursive:true, force:true }); deleted.push(snapshot.snapshotId); }
  }
  return deleted;
}

module.exports = { copyEvidenceTree, listEvidenceSnapshots, pruneEvidenceSnapshots };
