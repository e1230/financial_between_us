// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_build_stamp.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Completes once the signed-in user's `appBuild` is up to date (or there
/// is no session). Background writers (membership index, push token) wait
/// for it so the security rules do not deny them while the stamp is still
/// in flight at the first sign-in.
///
/// Never fails: `stampClientBuild` logs its own errors.

@ProviderFor(clientBuildStamp)
final clientBuildStampProvider = ClientBuildStampProvider._();

/// Completes once the signed-in user's `appBuild` is up to date (or there
/// is no session). Background writers (membership index, push token) wait
/// for it so the security rules do not deny them while the stamp is still
/// in flight at the first sign-in.
///
/// Never fails: `stampClientBuild` logs its own errors.

final class ClientBuildStampProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Completes once the signed-in user's `appBuild` is up to date (or there
  /// is no session). Background writers (membership index, push token) wait
  /// for it so the security rules do not deny them while the stamp is still
  /// in flight at the first sign-in.
  ///
  /// Never fails: `stampClientBuild` logs its own errors.
  ClientBuildStampProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clientBuildStampProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clientBuildStampHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return clientBuildStamp(ref);
  }
}

String _$clientBuildStampHash() => r'56668fe584445dfddc58b4681cc1d7fc5abb1d16';
