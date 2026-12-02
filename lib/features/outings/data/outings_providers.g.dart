// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outings_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The outings; creating one also tells the people in it.

@ProviderFor(outingsRepository)
final outingsRepositoryProvider = OutingsRepositoryProvider._();

/// The outings; creating one also tells the people in it.

final class OutingsRepositoryProvider
    extends
        $FunctionalProvider<
          OutingsRepository,
          OutingsRepository,
          OutingsRepository
        >
    with $Provider<OutingsRepository> {
  /// The outings; creating one also tells the people in it.
  OutingsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'outingsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$outingsRepositoryHash();

  @$internal
  @override
  $ProviderElement<OutingsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  OutingsRepository create(Ref ref) {
    return outingsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OutingsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OutingsRepository>(value),
    );
  }
}

String _$outingsRepositoryHash() => r'a633879d324080aa54de19d5fd60897f47a74b6a';

@ProviderFor(outingPhotoUploader)
final outingPhotoUploaderProvider = OutingPhotoUploaderProvider._();

final class OutingPhotoUploaderProvider
    extends
        $FunctionalProvider<
          OutingPhotoUploader,
          OutingPhotoUploader,
          OutingPhotoUploader
        >
    with $Provider<OutingPhotoUploader> {
  OutingPhotoUploaderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'outingPhotoUploaderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$outingPhotoUploaderHash();

  @$internal
  @override
  $ProviderElement<OutingPhotoUploader> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  OutingPhotoUploader create(Ref ref) {
    return outingPhotoUploader(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OutingPhotoUploader value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OutingPhotoUploader>(value),
    );
  }
}

String _$outingPhotoUploaderHash() =>
    r'4d4a4c9d1d660b6f92ed25d4f42f85192f9968d6';

@ProviderFor(outingActions)
final outingActionsProvider = OutingActionsProvider._();

final class OutingActionsProvider
    extends $FunctionalProvider<OutingActions, OutingActions, OutingActions>
    with $Provider<OutingActions> {
  OutingActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'outingActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$outingActionsHash();

  @$internal
  @override
  $ProviderElement<OutingActions> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  OutingActions create(Ref ref) {
    return outingActions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OutingActions value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OutingActions>(value),
    );
  }
}

String _$outingActionsHash() => r'3226162edf8104dfbdc9fc4a3d9315af49dd2547';

/// Sizes and crops the photo of the price editor.

@ProviderFor(photoProcessor)
final photoProcessorProvider = PhotoProcessorProvider._();

/// Sizes and crops the photo of the price editor.

final class PhotoProcessorProvider
    extends $FunctionalProvider<PhotoProcessor, PhotoProcessor, PhotoProcessor>
    with $Provider<PhotoProcessor> {
  /// Sizes and crops the photo of the price editor.
  PhotoProcessorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'photoProcessorProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$photoProcessorHash();

  @$internal
  @override
  $ProviderElement<PhotoProcessor> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PhotoProcessor create(Ref ref) {
    return photoProcessor(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PhotoProcessor value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PhotoProcessor>(value),
    );
  }
}

String _$photoProcessorHash() => r'a17be4676df5cce8975aaadcae8f6d67a94a341a';

/// Reads the prices marked on a photo; one recognizer while the editor is
/// open.

@ProviderFor(priceReader)
final priceReaderProvider = PriceReaderProvider._();

/// Reads the prices marked on a photo; one recognizer while the editor is
/// open.

final class PriceReaderProvider
    extends $FunctionalProvider<PriceReader, PriceReader, PriceReader>
    with $Provider<PriceReader> {
  /// Reads the prices marked on a photo; one recognizer while the editor is
  /// open.
  PriceReaderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'priceReaderProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$priceReaderHash();

  @$internal
  @override
  $ProviderElement<PriceReader> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PriceReader create(Ref ref) {
    return priceReader(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PriceReader value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PriceReader>(value),
    );
  }
}

String _$priceReaderHash() => r'd21a142b9d9be03494f8d5d4dd1d5e35b5ca3807';

/// Live outings of [groupId] that are not deleted, newest first; empty when
/// the user is not in the group.

@ProviderFor(groupOutingsList)
final groupOutingsListProvider = GroupOutingsListFamily._();

/// Live outings of [groupId] that are not deleted, newest first; empty when
/// the user is not in the group.

final class GroupOutingsListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<GroupOuting>>,
          List<GroupOuting>,
          Stream<List<GroupOuting>>
        >
    with
        $FutureModifier<List<GroupOuting>>,
        $StreamProvider<List<GroupOuting>> {
  /// Live outings of [groupId] that are not deleted, newest first; empty when
  /// the user is not in the group.
  GroupOutingsListProvider._({
    required GroupOutingsListFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'groupOutingsListProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$groupOutingsListHash();

  @override
  String toString() {
    return r'groupOutingsListProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<GroupOuting>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<GroupOuting>> create(Ref ref) {
    final argument = this.argument as String;
    return groupOutingsList(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GroupOutingsListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupOutingsListHash() => r'8e458985e429dfed77afa914e9448ae259be1cb3';

/// Live outings of [groupId] that are not deleted, newest first; empty when
/// the user is not in the group.

final class GroupOutingsListFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<GroupOuting>>, String> {
  GroupOutingsListFamily._()
    : super(
        retry: _noRetry,
        name: r'groupOutingsListProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Live outings of [groupId] that are not deleted, newest first; empty when
  /// the user is not in the group.

  GroupOutingsListProvider call(String groupId) =>
      GroupOutingsListProvider._(argument: groupId, from: this);

  @override
  String toString() => r'groupOutingsListProvider';
}

/// Live outing [outingId] of [groupId] (also once deleted).

@ProviderFor(outingById)
final outingByIdProvider = OutingByIdFamily._();

/// Live outing [outingId] of [groupId] (also once deleted).

final class OutingByIdProvider
    extends
        $FunctionalProvider<
          AsyncValue<GroupOuting?>,
          GroupOuting?,
          Stream<GroupOuting?>
        >
    with $FutureModifier<GroupOuting?>, $StreamProvider<GroupOuting?> {
  /// Live outing [outingId] of [groupId] (also once deleted).
  OutingByIdProvider._({
    required OutingByIdFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: _noRetry,
         name: r'outingByIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$outingByIdHash();

  @override
  String toString() {
    return r'outingByIdProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<GroupOuting?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<GroupOuting?> create(Ref ref) {
    final argument = this.argument as (String, String);
    return outingById(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is OutingByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$outingByIdHash() => r'8b59d0ed03b5e7a1d22dca12c45f50758b7eabd7';

/// Live outing [outingId] of [groupId] (also once deleted).

final class OutingByIdFamily extends $Family
    with $FunctionalFamilyOverride<Stream<GroupOuting?>, (String, String)> {
  OutingByIdFamily._()
    : super(
        retry: _noRetry,
        name: r'outingByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Live outing [outingId] of [groupId] (also once deleted).

  OutingByIdProvider call(String groupId, String outingId) =>
      OutingByIdProvider._(argument: (groupId, outingId), from: this);

  @override
  String toString() => r'outingByIdProvider';
}

/// Live debts of the outing [outingId], in any status.

@ProviderFor(outingDebts)
final outingDebtsProvider = OutingDebtsFamily._();

/// Live debts of the outing [outingId], in any status.

final class OutingDebtsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LedgerMovement>>,
          List<LedgerMovement>,
          Stream<List<LedgerMovement>>
        >
    with
        $FutureModifier<List<LedgerMovement>>,
        $StreamProvider<List<LedgerMovement>> {
  /// Live debts of the outing [outingId], in any status.
  OutingDebtsProvider._({
    required OutingDebtsFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: _noRetry,
         name: r'outingDebtsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$outingDebtsHash();

  @override
  String toString() {
    return r'outingDebtsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<LedgerMovement>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<LedgerMovement>> create(Ref ref) {
    final argument = this.argument as (String, String);
    return outingDebts(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is OutingDebtsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$outingDebtsHash() => r'75dc18d76d7af16992d06d96818f93a102bf2fdc';

/// Live debts of the outing [outingId], in any status.

final class OutingDebtsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<LedgerMovement>>,
          (String, String)
        > {
  OutingDebtsFamily._()
    : super(
        retry: _noRetry,
        name: r'outingDebtsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Live debts of the outing [outingId], in any status.

  OutingDebtsProvider call(String groupId, String outingId) =>
      OutingDebtsProvider._(argument: (groupId, outingId), from: this);

  @override
  String toString() => r'outingDebtsProvider';
}

/// The outings of the active group with their progress, computed from the
/// live active movements Saldos already reads. `null` without a group.

@ProviderFor(outingsOverview)
final outingsOverviewProvider = OutingsOverviewProvider._();

/// The outings of the active group with their progress, computed from the
/// live active movements Saldos already reads. `null` without a group.

final class OutingsOverviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<OutingsOverview?>,
          OutingsOverview?,
          FutureOr<OutingsOverview?>
        >
    with $FutureModifier<OutingsOverview?>, $FutureProvider<OutingsOverview?> {
  /// The outings of the active group with their progress, computed from the
  /// live active movements Saldos already reads. `null` without a group.
  OutingsOverviewProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'outingsOverviewProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$outingsOverviewHash();

  @$internal
  @override
  $FutureProviderElement<OutingsOverview?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<OutingsOverview?> create(Ref ref) {
    return outingsOverview(ref);
  }
}

String _$outingsOverviewHash() => r'fa085ff4f18e6d9a1876ead447863ae622230d5c';

/// The detail of the outing [outingId] of [groupId]; `null` when it does not
/// exist.

@ProviderFor(outingDetail)
final outingDetailProvider = OutingDetailFamily._();

/// The detail of the outing [outingId] of [groupId]; `null` when it does not
/// exist.

final class OutingDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<OutingProgress?>,
          OutingProgress?,
          FutureOr<OutingProgress?>
        >
    with $FutureModifier<OutingProgress?>, $FutureProvider<OutingProgress?> {
  /// The detail of the outing [outingId] of [groupId]; `null` when it does not
  /// exist.
  OutingDetailProvider._({
    required OutingDetailFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: _noRetry,
         name: r'outingDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$outingDetailHash();

  @override
  String toString() {
    return r'outingDetailProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<OutingProgress?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<OutingProgress?> create(Ref ref) {
    final argument = this.argument as (String, String);
    return outingDetail(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is OutingDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$outingDetailHash() => r'7c996430f9225401bcd3ca7b18c6056d338c03e1';

/// The detail of the outing [outingId] of [groupId]; `null` when it does not
/// exist.

final class OutingDetailFamily extends $Family
    with
        $FunctionalFamilyOverride<FutureOr<OutingProgress?>, (String, String)> {
  OutingDetailFamily._()
    : super(
        retry: _noRetry,
        name: r'outingDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The detail of the outing [outingId] of [groupId]; `null` when it does not
  /// exist.

  OutingDetailProvider call(String groupId, String outingId) =>
      OutingDetailProvider._(argument: (groupId, outingId), from: this);

  @override
  String toString() => r'outingDetailProvider';
}

/// Active members of [groupId] that can take part in an outing: the user
/// first, then in order of arrival.

@ProviderFor(outingMemberUids)
final outingMemberUidsProvider = OutingMemberUidsFamily._();

/// Active members of [groupId] that can take part in an outing: the user
/// first, then in order of arrival.

final class OutingMemberUidsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  /// Active members of [groupId] that can take part in an outing: the user
  /// first, then in order of arrival.
  OutingMemberUidsProvider._({
    required OutingMemberUidsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'outingMemberUidsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$outingMemberUidsHash();

  @override
  String toString() {
    return r'outingMemberUidsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    final argument = this.argument as String;
    return outingMemberUids(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is OutingMemberUidsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$outingMemberUidsHash() => r'c244b38b1a88ada3883f61d4b1111b008ec01650';

/// Active members of [groupId] that can take part in an outing: the user
/// first, then in order of arrival.

final class OutingMemberUidsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<String>>, String> {
  OutingMemberUidsFamily._()
    : super(
        retry: null,
        name: r'outingMemberUidsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Active members of [groupId] that can take part in an outing: the user
  /// first, then in order of arrival.

  OutingMemberUidsProvider call(String groupId) =>
      OutingMemberUidsProvider._(argument: groupId, from: this);

  @override
  String toString() => r'outingMemberUidsProvider';
}
