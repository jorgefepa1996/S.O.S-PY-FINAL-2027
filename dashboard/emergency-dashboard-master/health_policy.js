function isServiceReady(checks) {
  return Boolean(checks && checks.database && checks.firebaseAdmin && checks.sessionSecret && checks.evidenceStorage && checks.nodeFetch);
}
module.exports = { isServiceReady };
