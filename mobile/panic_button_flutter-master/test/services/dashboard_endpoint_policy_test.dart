import 'package:flutter_test/flutter_test.dart';
import 'package:panic_button_flutter/services/dashboard_endpoint_policy.dart';

void main() {
  const policy = DashboardEndpointPolicy(
    primaryBaseUrl: 'https://911.example.gov.py',
    fallbackBaseUrl: 'https://backup.example.gov.py',
    allowDebugLocalFallback: true,
  );

  test('acepta solo el host HTTPS primario configurado', () {
    expect(policy.isTrustedPrimary('https://911.example.gov.py'), isTrue);
    expect(policy.isTrustedPrimary('https://911.example.gov.py/'), isTrue);
    expect(policy.isTrustedPrimary('https://sub.911.example.gov.py'), isFalse);
    expect(policy.isTrustedPrimary('https://911.example.gov.py.evil.test'), isFalse);
    expect(policy.isTrustedPrimary('http://911.example.gov.py'), isFalse);
    expect(policy.isTrustedPrimary('https://user:pass@911.example.gov.py'), isFalse);
    expect(policy.isTrustedPrimary('https://911.example.gov.py/path'), isFalse);
    expect(policy.isTrustedPrimary('https://911.example.gov.py?redirect=evil'), isFalse);
    expect(policy.isTrustedPrimary(''), isFalse);
  });

  test('acepta solo fallback aprobado o loopback de emulador en debug', () {
    expect(policy.isTrustedFallback('https://backup.example.gov.py'), isTrue);
    expect(policy.isTrustedFallback('http://10.0.2.2:3002'), isTrue);
    expect(policy.isTrustedFallback('http://localhost:3002'), isTrue);
    expect(policy.isTrustedFallback('http://192.168.1.20:3002'), isFalse);
    expect(policy.isTrustedFallback('http://10.0.2.2:3001'), isFalse);
    expect(policy.isTrustedFallback('https://backup.example.gov.py.evil.test'), isFalse);
  });

  test('no permite fallback HTTP local en compilaciones release', () {
    const releasePolicy = DashboardEndpointPolicy(
      primaryBaseUrl: 'https://911.example.gov.py',
      fallbackBaseUrl: '',
      allowDebugLocalFallback: false,
    );
    expect(releasePolicy.isTrustedFallback('http://10.0.2.2:3002'), isFalse);
  });
}
