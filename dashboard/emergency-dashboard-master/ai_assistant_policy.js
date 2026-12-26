function isRestrictedInstitutionalQuery(question) {
  const original = String(question || '');
  const text = original.toLowerCase();
  const namedPerson = /(?:buscar|consultar|identificar|rastrear|localizar)\s+(?:a\s+)?[A-ZÁÉÍÓÚÑ][a-záéíóúñ]+\s+[A-ZÁÉÍÓÚÑ][a-záéíóúñ]+|nombre\s*[:=]\s*[A-ZÁÉÍÓÚÑ][a-záéíóúñ]+\s+[A-ZÁÉÍÓÚÑ][a-záéíóúñ]+/iu.test(original);
  return namedPerson || /orden(?:es)?\s+de\s+captura|antecedentes(?:\s+penales)?|reconocimiento\s+facial|identificaci[oó]n\s+facial|rostro|micr[oó]fono\s+de\s+(?:los\s+)?celulares|reconocimiento\s+de\s+voz|identificar\s+por\s+voz|huella\s+dactilar|biometr[ií]a|activar.{0,30}(?:c[aá]mara|micr[oó]fono)|escuchar\s+(?:a\s+)?(?:una\s+)?persona|(?:buscar|identificar|reconocer|rastrear|localizar)\s+(?:a\s+)?(?:una?\s+)?(?:persona|individuo)|b[uú]squeda\s+de\s+personas|persona\s+desaparecida|consultar\s+(?:personas|veh[ií]culos)|(?:buscar|identificar|rastrear|consultar)\s+(?:el\s+)?veh[ií]culo|matr[ií]cula|placa\s+(?:del\s+)?veh[ií]culo|c[eé]dula|documento\s+de\s+identidad|tel[eé]fono|n[uú]mero\s+de\s+contacto/.test(text) || /[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/i.test(text) || /(?:\+?595\s*)?09\d{2}[\s-]?\d{3}[\s-]?\d{3}/.test(text);
}

function sanitizeAiResult(result, allowedSourceIds) {
  const allowed = new Set(allowedSourceIds || []);
  const sourceIds = Array.isArray(result && result.sourceIds) ? result.sourceIds.filter(id => typeof id === 'string' && allowed.has(id)) : [];
  const status = ['grounded', 'insufficient_data', 'not_connected'].includes(result && result.status) ? result.status : 'insufficient_data';
  const answer = typeof (result && result.answer) === 'string' ? result.answer.slice(0, 5000) : 'No se pudo generar una respuesta verificable.';
  const recommendedActions = Array.isArray(result && result.recommendedActions) ? result.recommendedActions.filter(item => typeof item === 'string').slice(0, 5).map(item => item.slice(0, 300)) : [];
  return { answer, status: status === 'grounded' && sourceIds.length === 0 ? 'insufficient_data' : status, sourceIds, recommendedActions, requiresHumanReview: true };
}

module.exports = { isRestrictedInstitutionalQuery, sanitizeAiResult };
