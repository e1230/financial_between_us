import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'installed_build.g.dart';

/// Build number of the installed app (the `+N` of `pubspec.yaml`, the
/// Android `versionCode`).
///
/// It comes from the platform, never from `VERSION` in `.env`, which is
/// only text shown to the user.
@Riverpod(keepAlive: true)
Future<int> installedBuild(Ref ref) async {
  final info = await PackageInfo.fromPlatform();
  return int.tryParse(info.buildNumber) ?? 0;
}
