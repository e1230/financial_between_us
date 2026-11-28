import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'app_startup.dart';

part 'app_version.g.dart';

/// Version shown to the user, like "1.0.0" (splash and avatar menu).
///
/// Comes from `VERSION` in `.env`, read once app startup has loaded it. When
/// it is missing, falls back to the installed version (`pubspec.yaml`).
@Riverpod(keepAlive: true)
Future<String> appVersion(Ref ref) async {
  await ref.watch(appStartupProvider.future);
  return versionFromEnv(dotenv.env) ??
      (await PackageInfo.fromPlatform()).version;
}

/// The non-empty `VERSION` of [env], or `null`.
String? versionFromEnv(Map<String, String> env) {
  final version = env['VERSION']?.trim();
  return version == null || version.isEmpty ? null : version;
}
