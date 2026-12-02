import '../domain/app_config.dart';

/// Field names of `appConfig/{platform}`.
abstract final class AppConfigFields {
  static const String minBuild = 'minBuild';
  static const String latestBuild = 'latestBuild';
  static const String latestVersion = 'latestVersion';
  static const String updateUrl = 'updateUrl';
  static const String message = 'message';
}

/// Converts `appConfig/{platform}` documents to [AppConfig].
abstract final class AppConfigMapper {
  /// Reads a document; `null` when it does not exist or `minBuild` is not a
  /// number (a malformed policy is ignored, never enforced). A missing
  /// `latestBuild` defaults to `minBuild`.
  static AppConfig? fromFirestore(Map<String, dynamic>? data) {
    if (data == null) return null;
    final minBuild = data[AppConfigFields.minBuild];
    if (minBuild is! num) return null;
    final latestBuild = data[AppConfigFields.latestBuild];
    return AppConfig(
      minBuild: minBuild.toInt(),
      latestBuild: latestBuild is num ? latestBuild.toInt() : minBuild.toInt(),
      latestVersion: _text(data[AppConfigFields.latestVersion]) ?? '',
      updateUrl: _text(data[AppConfigFields.updateUrl]),
      message: _text(data[AppConfigFields.message]),
    );
  }

  static String? _text(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
