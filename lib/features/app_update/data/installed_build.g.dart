// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'installed_build.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Build number of the installed app (the `+N` of `pubspec.yaml`, the
/// Android `versionCode`).
///
/// It comes from the platform, never from `VERSION` in `.env`, which is
/// only text shown to the user.

@ProviderFor(installedBuild)
final installedBuildProvider = InstalledBuildProvider._();

/// Build number of the installed app (the `+N` of `pubspec.yaml`, the
/// Android `versionCode`).
///
/// It comes from the platform, never from `VERSION` in `.env`, which is
/// only text shown to the user.

final class InstalledBuildProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  /// Build number of the installed app (the `+N` of `pubspec.yaml`, the
  /// Android `versionCode`).
  ///
  /// It comes from the platform, never from `VERSION` in `.env`, which is
  /// only text shown to the user.
  InstalledBuildProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'installedBuildProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$installedBuildHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return installedBuild(ref);
  }
}

String _$installedBuildHash() => r'821b28d794a8a4d8d0902885696542cf57f5e69c';
