import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_settings.g.dart';

/// System shortcuts: the settings screen of the app (permissions,
/// notifications) and links in the browser.
abstract interface class AppSettings {
  Future<void> open();

  /// Opens [url] in the browser (e.g. the download of an app update).
  Future<void> openUrl(String url);
}

/// [AppSettings] over the `fbu/system` channel, handled by `MainActivity`
/// with `ACTION_APPLICATION_DETAILS_SETTINGS` and `ACTION_VIEW`.
class MethodChannelAppSettings implements AppSettings {
  const MethodChannelAppSettings([this._channel = channel]);

  final MethodChannel _channel;

  static const MethodChannel channel = MethodChannel('fbu/system');
  static const String openMethod = 'openAppSettings';
  static const String openUrlMethod = 'openUrl';
  static const String urlArgument = 'url';

  @override
  Future<void> open() => _channel.invokeMethod<void>(openMethod);

  @override
  Future<void> openUrl(String url) =>
      _channel.invokeMethod<void>(openUrlMethod, {urlArgument: url});
}

@Riverpod(keepAlive: true)
AppSettings appSettings(Ref ref) => const MethodChannelAppSettings();
