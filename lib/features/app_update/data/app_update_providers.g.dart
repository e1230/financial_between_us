// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_update_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appConfigRepository)
final appConfigRepositoryProvider = AppConfigRepositoryProvider._();

final class AppConfigRepositoryProvider
    extends
        $FunctionalProvider<
          AppConfigRepository,
          AppConfigRepository,
          AppConfigRepository
        >
    with $Provider<AppConfigRepository> {
  AppConfigRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appConfigRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appConfigRepositoryHash();

  @$internal
  @override
  $ProviderElement<AppConfigRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AppConfigRepository create(Ref ref) {
    return appConfigRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppConfigRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppConfigRepository>(value),
    );
  }
}

String _$appConfigRepositoryHash() =>
    r'cb6a4b860b46e1dc8a4b0018f4737ebfaa87ed72';

@ProviderFor(dismissedUpdateRepository)
final dismissedUpdateRepositoryProvider = DismissedUpdateRepositoryProvider._();

final class DismissedUpdateRepositoryProvider
    extends
        $FunctionalProvider<
          DismissedUpdateRepository,
          DismissedUpdateRepository,
          DismissedUpdateRepository
        >
    with $Provider<DismissedUpdateRepository> {
  DismissedUpdateRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dismissedUpdateRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dismissedUpdateRepositoryHash();

  @$internal
  @override
  $ProviderElement<DismissedUpdateRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DismissedUpdateRepository create(Ref ref) {
    return dismissedUpdateRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DismissedUpdateRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DismissedUpdateRepository>(value),
    );
  }
}

String _$dismissedUpdateRepositoryHash() =>
    r'8f81dfe049e5230514a13d56db1afb3023dcd732';

/// What the installed build must do, live: it changes the moment the
/// remote policy is edited.
///
/// Waits for app startup (Firebase). Without a readable policy it is
/// [UpToDate].

@ProviderFor(updateStatus)
final updateStatusProvider = UpdateStatusProvider._();

/// What the installed build must do, live: it changes the moment the
/// remote policy is edited.
///
/// Waits for app startup (Firebase). Without a readable policy it is
/// [UpToDate].

final class UpdateStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<UpdateStatus>,
          UpdateStatus,
          Stream<UpdateStatus>
        >
    with $FutureModifier<UpdateStatus>, $StreamProvider<UpdateStatus> {
  /// What the installed build must do, live: it changes the moment the
  /// remote policy is edited.
  ///
  /// Waits for app startup (Firebase). Without a readable policy it is
  /// [UpToDate].
  UpdateStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateStatusProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateStatusHash();

  @$internal
  @override
  $StreamProviderElement<UpdateStatus> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<UpdateStatus> create(Ref ref) {
    return updateStatus(ref);
  }
}

String _$updateStatusHash() => r'5413996bcca452ce38d6862556842ccf3cf4d7f3';
