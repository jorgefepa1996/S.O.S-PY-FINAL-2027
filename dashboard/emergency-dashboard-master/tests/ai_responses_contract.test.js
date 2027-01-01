const assert = require('assert');
const { buildAiResponseRequest, RESPONSE_FORMAT } = require('../ai_responses_contract');

const request = buildAiResponseRequest({
  model: 'gpt-6.3-astra',
  instructions: 'Asistencia operacional segura.',
  question: 'Estado de EMG_1234',
  operationalContext: [{ sourceId: 'emergency:EMG_1234', status: 'active' }]
});

assert.strictEqual(request.model, 'gpt-6.3-astra');
assert.strictEqual(request.store, false);
assert.strictEqual(request.max_output_tokens, 900);
assert.deepStrictEqual(JSON.parse(request.input), {
  question: 'Estado de EMG_1234',
  operationalContext: [{ sourceId: 'emergency:EMG_1234', status: 'active' }]
});
assert.strictEqual(request.text.format.type, 'json_schema');
assert.strictEqual(request.text.format.strict, true);
assert.deepStrictEqual(request.text.format.schema.required, [
  'answer', 'status', 'sourceIds', 'recommendedActions', 'requiresHumanReview'
]);
assert.throws(() => buildAiResponseRequest({
  model: '', instructions: 'x', question: 'y', operationalContext: []
}), /OPENAI_MODEL/);
assert.throws(() => buildAiResponseRequest({
  model: 'gpt-6.3-astra', instructions: 'x', question: 'y', operationalContext: {}
}), /array/);
console.log('ai_responses_contract.test.js: PASS');
