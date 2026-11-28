import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_settings.g.dart';

/// Opens the system settings screen of the app (permissions, notifications).
abstract interface class AppSettings {
  Future<void> open();
}

/// [AppSettings] over the `fbu/system` channel, handled by `MainActivity`
/// with `ACTION_APPLICATION_DETAILS_SETTINGS`.
class MethodChannelAppSettings implements AppSettings {
  const MethodChannelAppSettings([this._channel = channel]);

  final MethodChannel _channel;

  static const MethodChannel channel = MethodChannel('fbu/system');
  static const String openMethod = 'openAppSettings';

  @override
  Future<void> open() => _channel.invokeMethod<void>(openMethod);
}

@Riverpod(keepAlive: true)
AppSettings appSettings(Ref ref) => const MethodChannelAppSettings();
