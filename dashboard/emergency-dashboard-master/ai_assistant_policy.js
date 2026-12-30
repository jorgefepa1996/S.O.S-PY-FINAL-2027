function isRestrictedInstitutionalQuery(question) {
  const original = String(question || '');
  const text = original.toLowerCase();
  const namedPerson = /(?:buscar|consultar|identificar|rastrear|localizar)\s+(?:a\s+)?[A-ZÁÉÍÓÚÑ][a-záéíóúñ]+\s+[A-ZÁÉÍÓÚÑ][a-záéíóúñ]+|nombre\s*[:=]\s*[A-ZÁÉÍÓÚÑ][a-záéíóúñ]+\s+[A-ZÁÉÍÓÚÑ][a-záéíóúñ]+/iu.test(original);
  return namedPerson || /orden(?:es)?\s+de\s+captura|antecedentes(?:\s+penales)?|reconocimiento\s+facial|identificaci[oó]n\s+facial|rostro|micr[oó]fono\s+de\s+(?:los\s+)?celulares|reconocimiento\s+de\s+voz|identificar\s+por\s+voz|huella\s+dactilar|biometr[ií]a|activar.{0,30}(?:c[aá]mara|micr[oó]fono)|escuchar\s+(?:a\s+)?(?:una\s+)?persona|(?:buscar|identificar|reconocer|rastrear|localizar)\s+(?:a\s+)?(?:una?\s+)?(?:persona|individuo)|b[uú]squeda\s+de\s+personas|persona\s+desaparecida|consultar\s+(?:personas|veh[ií]culos)|(?:buscar|identificar|rastrear|consultar)\s+(?:el\s+)?veh[ií]culo|matr[ií]cula|placa\s+(?:del\s+)?veh[ií]culo|c[eé]dula|documento\s+de\s+identidad|tel[eé]fono|n[uú]mero\s+de\s+contacto/.test(text) || /[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/i.test(text) || /(?:\+?595\s*)?09\d{2}[\s-]?\d{3}[\s-]?\d{3}/.test(text);
}

function unverifiedResult(status = 'insufficient_data') {
  return {
    answer: status === 'not_connected'
      ? 'La fuente necesaria no está conectada. Verificá el expediente directamente.'
      : 'No hay una respuesta verificable con las fuentes autorizadas. Revisá el expediente directamente.',
    status,
    sourceIds: [],
    recommendedActions: [],
    requiresHumanReview: true
  };
}

function sanitizeAiResult(result, allowedSourceIds) {
  // Never pass through provider prose/actions when validation or grounding fails.
  if (!result || typeof result !== 'object' || Array.isArray(result)) return unverifiedResult();
  if (result.status === 'not_connected') return unverifiedResult('not_connected');
  if (result.status !== 'grounded') return unverifiedResult();
  if (typeof result.answer !== 'string' || !result.answer.trim() || result.answer.length > 5000 ||
      !Array.isArray(result.sourceIds) || !result.sourceIds.length ||
      !Array.isArray(result.recommendedActions) || result.recommendedActions.length > 5 ||
      !result.recommendedActions.every(item => typeof item === 'string' && item.trim() && item.length <= 300)) {
    return unverifiedResult();
  }
  const allowed = new Set(Array.isArray(allowedSourceIds) ? allowedSourceIds : []);
  if (!result.sourceIds.every(id => typeof id === 'string' && allowed.has(id))) return unverifiedResult();
  const sourceIds = [...new Set(result.sourceIds)];
  // Defense in depth only: lexical screening is not a substitute for access
  // control, verified source evidence or human judgment.
  if ([result.answer, ...result.recommendedActions].some(isRestrictedInstitutionalQuery)) return unverifiedResult();
  return { answer: result.answer, status: 'grounded', sourceIds,
    recommendedActions: result.recommendedActions, requiresHumanReview: true };
}

module.exports = { isRestrictedInstitutionalQuery, sanitizeAiResult };
