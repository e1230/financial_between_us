import 'package:financial_between_us/core/startup/app_version.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('versionFromEnv', () {
    test('reads VERSION, trimmed', () {
      expect(versionFromEnv(const {'VERSION': ' 1.0.0 '}), '1.0.0');
    });

    test('is null when VERSION is missing or blank', () {
      expect(versionFromEnv(const {}), isNull);
      expect(versionFromEnv(const {'VERSION': '  '}), isNull);
    });
  });
}
