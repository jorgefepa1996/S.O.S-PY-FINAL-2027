const RESPONSE_FORMAT = Object.freeze({
  type: 'json_schema',
  name: 'sospy_ai_assistance',
  strict: true,
  schema: {
    type: 'object',
    additionalProperties: false,
    properties: {
      answer: { type: 'string' },
      status: { type: 'string', enum: ['grounded', 'insufficient_data', 'not_connected'] },
      sourceIds: { type: 'array', items: { type: 'string' } },
      recommendedActions: { type: 'array', items: { type: 'string' } },
      requiresHumanReview: { type: 'boolean' }
    },
    required: ['answer', 'status', 'sourceIds', 'recommendedActions', 'requiresHumanReview']
  }
});

function buildAiResponseRequest({ model, instructions, question, operationalContext }) {
  if (typeof model !== 'string' || !model.trim()) throw new TypeError('OPENAI_MODEL must be configured explicitly');
  if (typeof instructions !== 'string' || !instructions.trim()) throw new TypeError('AI instructions are required');
  if (typeof question !== 'string' || !question.trim()) throw new TypeError('A non-empty question is required');
  if (!Array.isArray(operationalContext)) throw new TypeError('Operational context must be an array');

  return {
    model: model.trim(),
    instructions,
    input: JSON.stringify({ question: question.trim(), operationalContext }),
    store: false,
    max_output_tokens: 900,
    text: { format: RESPONSE_FORMAT }
  };
}

module.exports = { buildAiResponseRequest, RESPONSE_FORMAT };
