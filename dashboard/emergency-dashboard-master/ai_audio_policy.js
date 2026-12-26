'use strict';
const ALLOWED_AUDIO_MIME = new Set(['audio/webm','audio/mp4','audio/ogg','audio/wav','audio/mpeg','audio/flac']);
function validateAudioTranscriptionRequest(mimeType, sizeBytes) {
  if (!ALLOWED_AUDIO_MIME.has(String(mimeType || '').split(';')[0].toLowerCase())) return 'Formato de audio no permitido';
  if (!Number.isInteger(sizeBytes) || sizeBytes < 1 || sizeBytes > 20 * 1024 * 1024) return 'El audio debe tener entre 1 byte y 20 MB';
  return null;
}
module.exports = { validateAudioTranscriptionRequest };
