import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_config.freezed.dart';

/// Remote version policy of the app (`appConfig/android` in Firestore).
///
/// Edited by hand from the Firebase console. Builds are compared as
/// integers (the `+N` of `pubspec.yaml`, the Android `versionCode`), never
/// the display version, so "1.10.0" vs "1.9.0" cannot be misread.
@freezed
abstract class AppConfig with _$AppConfig {
  const factory AppConfig({
    /// Oldest build allowed to run; anything lower is blocked.
    required int minBuild,

    /// Newest build published; anything lower is only invited to update.
    required int latestBuild,

    /// Version shown to the user ("1.1.0"). Display only.
    @Default('') String latestVersion,

    /// Where to download the update. Without it the screen asks the user
    /// to request the new APK.
    String? updateUrl,

    /// Extra text shown under the update message.
    String? message,
  }) = _AppConfig;
}
