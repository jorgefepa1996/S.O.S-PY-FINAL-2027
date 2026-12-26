'use strict';
const assert = require('assert');
const fs = require('fs');
const path = require('path');
const source = fs.readFileSync(path.join(__dirname,'..','server.js'),'utf8');
function routeLine(fragment) {
  const line = source.split('\n').find(value => value.includes(fragment));
  assert.ok(line, `Ruta no encontrada: ${fragment}`);
  return line;
}
function routeBlock(fragment) {
  const start = source.indexOf(fragment);
  assert.ok(start >= 0, `Ruta no encontrada: ${fragment}`);
  const next = source.indexOf('\napp.', start + fragment.length);
  return source.slice(start, next >= 0 ? next : undefined);
}
assert.ok(routeLine("app.post('/api/mobile/emergencies/:id/evidence'").includes('requireCitizenAuth'));
for (const fragment of [
  "app.post('/api/police/mobile/device-token'",
  "app.get('/api/police/mobile/me'",
  "app.get('/api/police/mobile/assignments'",
  "app.post('/api/police/mobile/assignments/:id/ack'",
  "app.patch('/api/police/mobile/assignments/:id/status'",
  "app.post('/api/police/mobile/location'"
]) assert.ok(routeLine(fragment).includes('requirePoliceAgent'), `${fragment} debe usar requirePoliceAgent`);
for (const fragment of [
  "app.get('/api/system/backups/evidence'",
  "app.post('/api/system/backups/evidence'",
  "app.get('/api/system/backups'",
  "app.post('/api/system/backups'"
]) { const line=routeLine(fragment); assert.ok(line.includes('requireAuth') && line.includes("requirePermission('system.backup')")); }
assert.ok(routeBlock("app.get('/api/evidence/preview/:token'").includes('verifyEvidencePreviewToken'));
assert.ok(routeLine("app.post('/api/ai/transcribe'").includes("requirePermission('ai.assist.use')"));
console.log('route_auth_matrix.test.js: PASS');
