import 'package:financial_between_us/features/app_update/domain/app_config.dart';
import 'package:financial_between_us/features/app_update/domain/update_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const config = AppConfig(minBuild: 3, latestBuild: 5, latestVersion: '1.2.0');

  group('evaluateUpdate', () {
    test('below minBuild is required', () {
      final status = evaluateUpdate(installedBuild: 2, config: config);
      expect(status, isA<UpdateRequired>());
      expect((status as UpdateRequired).config, config);
    });

    test('exactly minBuild is optional while below latestBuild', () {
      expect(
        evaluateUpdate(installedBuild: 3, config: config),
        isA<UpdateOptional>(),
      );
      expect(
        evaluateUpdate(installedBuild: 4, config: config),
        isA<UpdateOptional>(),
      );
    });

    test('latestBuild and above are up to date', () {
      expect(
        evaluateUpdate(installedBuild: 5, config: config),
        isA<UpToDate>(),
      );
      expect(
        evaluateUpdate(installedBuild: 9, config: config),
        isA<UpToDate>(),
      );
    });

    test('without a config the app keeps working (fail-open)', () {
      expect(evaluateUpdate(installedBuild: 1), isA<UpToDate>());
    });

    test('required wins when latestBuild is below minBuild', () {
      const odd = AppConfig(minBuild: 6, latestBuild: 4);
      expect(
        evaluateUpdate(installedBuild: 5, config: odd),
        isA<UpdateRequired>(),
      );
      expect(evaluateUpdate(installedBuild: 6, config: odd), isA<UpToDate>());
    });

    test('minBuild 0 never blocks (rollback)', () {
      const open = AppConfig(minBuild: 0, latestBuild: 0);
      expect(evaluateUpdate(installedBuild: 1, config: open), isA<UpToDate>());
    });
  });
}
