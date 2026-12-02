import 'package:financial_between_us/features/app_update/data/app_config_mapper.dart';
import 'package:financial_between_us/features/app_update/domain/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppConfigMapper.fromFirestore', () {
    test('reads every field', () {
      final config = AppConfigMapper.fromFirestore({
        'minBuild': 3,
        'latestBuild': 4,
        'latestVersion': '1.1.0',
        'updateUrl': 'https://example.com/fbu.apk',
        'message': 'Hay mejoras importantes',
      });
      expect(
        config,
        const AppConfig(
          minBuild: 3,
          latestBuild: 4,
          latestVersion: '1.1.0',
          updateUrl: 'https://example.com/fbu.apk',
          message: 'Hay mejoras importantes',
        ),
      );
    });

    test('optional fields are null or empty when missing or blank', () {
      final config = AppConfigMapper.fromFirestore({
        'minBuild': 3,
        'latestBuild': 3,
        'updateUrl': '  ',
        'message': 7,
      })!;
      expect(config.latestVersion, '');
      expect(config.updateUrl, isNull);
      expect(config.message, isNull);
    });

    test('latestBuild defaults to minBuild', () {
      expect(AppConfigMapper.fromFirestore({'minBuild': 3})!.latestBuild, 3);
    });

    test('accepts numbers stored as doubles', () {
      final config = AppConfigMapper.fromFirestore({
        'minBuild': 3.0,
        'latestBuild': 4.0,
      })!;
      expect((config.minBuild, config.latestBuild), (3, 4));
    });

    test('a missing or malformed document is ignored', () {
      expect(AppConfigMapper.fromFirestore(null), isNull);
      expect(AppConfigMapper.fromFirestore({}), isNull);
      expect(AppConfigMapper.fromFirestore({'minBuild': '3'}), isNull);
    });
  });
}
