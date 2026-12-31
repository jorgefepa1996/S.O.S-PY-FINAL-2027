import 'package:flutter_test/flutter_test.dart';
import 'package:panic_button_flutter/services/ci_normalizer.dart';

void main() {
  group('normalizeParaguayanCi', () {
    test('removes dots used as thousands separators', () {
      expect(normalizeParaguayanCi('1.234.567'), '1234567');
    });

    test('removes surrounding and embedded whitespace', () {
      expect(normalizeParaguayanCi(' 1.234 567 '), '1234567');
    });

    test('keeps digits unchanged when already canonical', () {
      expect(normalizeParaguayanCi('1234567'), '1234567');
    });

    test('returns empty for empty input', () {
      expect(normalizeParaguayanCi(' .  '), '');
    });
  });

  group('normalizeCitizenEmail', () {
    test('trims surrounding whitespace', () {
      expect(normalizeCitizenEmail('  user@example.com  '), 'user@example.com');
    });

    test('matches email addresses without case differences', () {
      expect(normalizeCitizenEmail('JorgeFele101012@GMAIL.COM'),
          'jorgefele101012@gmail.com');
    });
  });
}
