'use strict';
function sanitizeAiAssignment(item) {
  return {
    assignmentId:String(item && item.id || ''),
    unitCode:String(item && item.unit_code || ''),
    department:String(item && item.department || ''),
    status:String(item && item.status || 'unknown'),
    assignedAt:item && item.assigned_at || null,
    releasedAt:item && item.released_at || null
  };
}
function sanitizeAiEvidenceMetadata(item) {
  return {
    evidenceId:String(item && item.id || ''),
    mode:String(item && item.evidence_mode || 'unknown'),
    mimeType:String(item && item.mime_type || 'unknown'),
    sizeBytes:Number.isFinite(Number(item && item.file_size)) ? Number(item.file_size) : null,
    uploadedAt:item && item.uploaded_at || null,
    status:String(item && item.status || 'unknown')
  };
}
module.exports = { sanitizeAiAssignment, sanitizeAiEvidenceMetadata };
