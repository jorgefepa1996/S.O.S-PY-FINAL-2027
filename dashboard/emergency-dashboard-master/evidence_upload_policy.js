'use strict';

function validateEvidenceUploadMetadata(input) {
  const modes = ['audio', 'video', 'audio_video'];
  const mimeTypes = input.mode === 'audio' ? ['audio/mp4', 'audio/aac'] : ['video/mp4'];
  if (!/^EMG_[0-9]{10,20}$/.test(input.emergencyId || '')) return 'Identificador de emergencia inválido';
  if (typeof input.clientEvidenceId !== 'string' || !/^[A-Za-z0-9_-]{10,100}$/.test(input.clientEvidenceId)) return 'Identificador de evidencia inválido';
  if (!modes.includes(input.mode)) return 'Modo de evidencia inválido';
  if (input.consent !== 'yes') return 'Falta consentimiento explícito';
  if (!mimeTypes.includes(input.mimeType)) return 'Tipo de archivo no permitido para el modo elegido';
  if (!input.startedAt || !input.stoppedAt || !Number.isFinite(Date.parse(input.startedAt)) || !Number.isFinite(Date.parse(input.stoppedAt)) || Date.parse(input.stoppedAt) < Date.parse(input.startedAt)) return 'Fechas de evidencia inválidas';
  if (!Number.isInteger(input.sizeBytes) || input.sizeBytes < 1 || input.sizeBytes > 100 * 1024 * 1024) return 'Tamaño de evidencia inválido';
  return null;
}

module.exports = { validateEvidenceUploadMetadata };
