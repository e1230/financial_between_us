// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invite_links.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Base of the invitation links: the notifications Worker
/// (`NOTIFICATIONS_WORKER_URL` in `.env`), which also serves them. `null`
/// without it (tests, a clone without `.env`): only the code is shared.

@ProviderFor(inviteBaseUrl)
final inviteBaseUrlProvider = InviteBaseUrlProvider._();

/// Base of the invitation links: the notifications Worker
/// (`NOTIFICATIONS_WORKER_URL` in `.env`), which also serves them. `null`
/// without it (tests, a clone without `.env`): only the code is shared.

final class InviteBaseUrlProvider extends $FunctionalProvider<Uri?, Uri?, Uri?>
    with $Provider<Uri?> {
  /// Base of the invitation links: the notifications Worker
  /// (`NOTIFICATIONS_WORKER_URL` in `.env`), which also serves them. `null`
  /// without it (tests, a clone without `.env`): only the code is shared.
  InviteBaseUrlProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inviteBaseUrlProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inviteBaseUrlHash();

  @$internal
  @override
  $ProviderElement<Uri?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Uri? create(Ref ref) {
    return inviteBaseUrl(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Uri? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Uri?>(value),
    );
  }
}

String _$inviteBaseUrlHash() => r'4705dad5400ac66b1449d21570f85a02cb6d7325';

@ProviderFor(inviteLinkSource)
final inviteLinkSourceProvider = InviteLinkSourceProvider._();

final class InviteLinkSourceProvider
    extends
        $FunctionalProvider<
          InviteLinkSource,
          InviteLinkSource,
          InviteLinkSource
        >
    with $Provider<InviteLinkSource> {
  InviteLinkSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inviteLinkSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inviteLinkSourceHash();

  @$internal
  @override
  $ProviderElement<InviteLinkSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  InviteLinkSource create(Ref ref) {
    return inviteLinkSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InviteLinkSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InviteLinkSource>(value),
    );
  }
}

String _$inviteLinkSourceHash() => r'542fda55128dabee13b2af7aef51f2889e4ff072';

/// Join code of an invitation the user opened, waiting for the Home (with a
/// session) to start joining. See `HomeShell`.

@ProviderFor(PendingInvite)
final pendingInviteProvider = PendingInviteProvider._();

/// Join code of an invitation the user opened, waiting for the Home (with a
/// session) to start joining. See `HomeShell`.
final class PendingInviteProvider
    extends $NotifierProvider<PendingInvite, String?> {
  /// Join code of an invitation the user opened, waiting for the Home (with a
  /// session) to start joining. See `HomeShell`.
  PendingInviteProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingInviteProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingInviteHash();

  @$internal
  @override
  PendingInvite create() => PendingInvite();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$pendingInviteHash() => r'14aabd096c7c035713e93d722a6782ee4501855c';

/// Join code of an invitation the user opened, waiting for the Home (with a
/// session) to start joining. See `HomeShell`.

abstract class _$PendingInvite extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Reads the link that launched the app and listens for the next ones,
/// once app startup is done. Links that are not invitations are ignored.

@ProviderFor(inviteLinksSetup)
final inviteLinksSetupProvider = InviteLinksSetupProvider._();

/// Reads the link that launched the app and listens for the next ones,
/// once app startup is done. Links that are not invitations are ignored.

final class InviteLinksSetupProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Reads the link that launched the app and listens for the next ones,
  /// once app startup is done. Links that are not invitations are ignored.
  InviteLinksSetupProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inviteLinksSetupProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inviteLinksSetupHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return inviteLinksSetup(ref);
  }
}

String _$inviteLinksSetupHash() => r'c669175fc6098468463aa64403875c291138c722';
