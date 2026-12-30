const assert = require('assert');
const { isRestrictedInstitutionalQuery, sanitizeAiResult } = require('../ai_assistant_policy');
assert.strictEqual(isRestrictedInstitutionalQuery('¿Cuál es el estado de la emergencia EMG_1730000000000?'), false);
assert.strictEqual(isRestrictedInstitutionalQuery('Buscar una persona por reconocimiento facial'), true);
assert.strictEqual(isRestrictedInstitutionalQuery('Activar cámara del celular a distancia'), true);
assert.strictEqual(isRestrictedInstitutionalQuery('Identificar por voz'), true);
assert.strictEqual(isRestrictedInstitutionalQuery('Buscar a Juan Pérez'), true);
assert.strictEqual(isRestrictedInstitutionalQuery('Consultar orden de captura'), true);
assert.strictEqual(isRestrictedInstitutionalQuery('Enviar al correo persona@example.com'), true);
assert.strictEqual(isRestrictedInstitutionalQuery('Teléfono 0981 123456'), true);
const trusted = ['emergency:EMG_1'];
const valid = {status:'grounded',answer:'Estado verificado',sourceIds:['emergency:EMG_1','emergency:EMG_1'],recommendedActions:['Revisar el expediente'],requiresHumanReview:false};
const safe = sanitizeAiResult(valid, trusted);
assert.deepStrictEqual(safe.sourceIds, trusted);
assert.strictEqual(safe.status, 'grounded');
assert.strictEqual(safe.requiresHumanReview, true);
for (const input of [
  null, [],
  {...valid, status:'insufficient_data', answer:'Contenido no verificable'},
  {...valid, status:'invalid', answer:'Contenido no verificable'},
  {...valid, sourceIds:[]},
  {...valid, sourceIds:['emergency:EMG_1','fake']},
  {...valid, answer:'   '},
  {...valid, answer:{text:'invalid'}},
  {...valid, answer:'Confirmar identidad mediante reconocimiento facial'},
  {...valid, recommendedActions:['Activar cámara del celular a distancia']},
  {...valid, recommendedActions:['Obtener el teléfono 0981 123456']},
  {...valid, recommendedActions:[42]},
  {...valid, recommendedActions:Array(6).fill('Revisar')},
  {...valid, answer:'X'.repeat(5001)}
]) {
  const rejected = sanitizeAiResult(input, trusted);
  assert.strictEqual(rejected.status, 'insufficient_data');
  assert.deepStrictEqual(rejected.sourceIds, []);
  assert.deepStrictEqual(rejected.recommendedActions, []);
  assert.strictEqual(rejected.requiresHumanReview, true);
  assert.ok(rejected.answer.startsWith('No hay una respuesta verificable'));
}
const disconnected = sanitizeAiResult({...valid,status:'not_connected'}, trusted);
assert.equal(disconnected.status, 'not_connected');
assert.deepStrictEqual(disconnected.recommendedActions, []);
assert.deepStrictEqual(disconnected.sourceIds, []);
console.log('ai_assistant_policy.test.js: PASS');
