// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_version.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Version shown to the user, like "1.0.0" (splash and avatar menu).
///
/// Comes from `VERSION` in `.env`, read once app startup has loaded it. When
/// it is missing, falls back to the installed version (`pubspec.yaml`).

@ProviderFor(appVersion)
final appVersionProvider = AppVersionProvider._();

/// Version shown to the user, like "1.0.0" (splash and avatar menu).
///
/// Comes from `VERSION` in `.env`, read once app startup has loaded it. When
/// it is missing, falls back to the installed version (`pubspec.yaml`).

final class AppVersionProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  /// Version shown to the user, like "1.0.0" (splash and avatar menu).
  ///
  /// Comes from `VERSION` in `.env`, read once app startup has loaded it. When
  /// it is missing, falls back to the installed version (`pubspec.yaml`).
  AppVersionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appVersionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appVersionHash();

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    return appVersion(ref);
  }
}

String _$appVersionHash() => r'09715f396b923006b310336dda841a0d8d998798';
