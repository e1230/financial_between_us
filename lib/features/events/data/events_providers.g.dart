// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'events_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The events; creating one also tells the people in it.

@ProviderFor(eventsRepository)
final eventsRepositoryProvider = EventsRepositoryProvider._();

/// The events; creating one also tells the people in it.

final class EventsRepositoryProvider
    extends
        $FunctionalProvider<
          EventsRepository,
          EventsRepository,
          EventsRepository
        >
    with $Provider<EventsRepository> {
  /// The events; creating one also tells the people in it.
  EventsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'eventsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$eventsRepositoryHash();

  @$internal
  @override
  $ProviderElement<EventsRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  EventsRepository create(Ref ref) {
    return eventsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EventsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EventsRepository>(value),
    );
  }
}

String _$eventsRepositoryHash() => r'567576f6dbe3d4fa69299d65eaa54c3d38024c6a';

@ProviderFor(eventPhotoUploader)
final eventPhotoUploaderProvider = EventPhotoUploaderProvider._();

final class EventPhotoUploaderProvider
    extends
        $FunctionalProvider<
          EventPhotoUploader,
          EventPhotoUploader,
          EventPhotoUploader
        >
    with $Provider<EventPhotoUploader> {
  EventPhotoUploaderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'eventPhotoUploaderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$eventPhotoUploaderHash();

  @$internal
  @override
  $ProviderElement<EventPhotoUploader> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  EventPhotoUploader create(Ref ref) {
    return eventPhotoUploader(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EventPhotoUploader value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EventPhotoUploader>(value),
    );
  }
}

String _$eventPhotoUploaderHash() =>
    r'40fc29dc2756d0f6ad5adab62ed90ff49304e282';

@ProviderFor(eventActions)
final eventActionsProvider = EventActionsProvider._();

final class EventActionsProvider
    extends $FunctionalProvider<EventActions, EventActions, EventActions>
    with $Provider<EventActions> {
  EventActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'eventActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$eventActionsHash();

  @$internal
  @override
  $ProviderElement<EventActions> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  EventActions create(Ref ref) {
    return eventActions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EventActions value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EventActions>(value),
    );
  }
}

String _$eventActionsHash() => r'1af567349788d5a195f2027c9c3af6316513886f';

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

/// Live events of [groupId] that are not deleted, newest first; empty when
/// the user is not in the group.

@ProviderFor(groupEventsList)
final groupEventsListProvider = GroupEventsListFamily._();

/// Live events of [groupId] that are not deleted, newest first; empty when
/// the user is not in the group.

final class GroupEventsListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<GroupEvent>>,
          List<GroupEvent>,
          Stream<List<GroupEvent>>
        >
    with $FutureModifier<List<GroupEvent>>, $StreamProvider<List<GroupEvent>> {
  /// Live events of [groupId] that are not deleted, newest first; empty when
  /// the user is not in the group.
  GroupEventsListProvider._({
    required GroupEventsListFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'groupEventsListProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$groupEventsListHash();

  @override
  String toString() {
    return r'groupEventsListProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<GroupEvent>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<GroupEvent>> create(Ref ref) {
    final argument = this.argument as String;
    return groupEventsList(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GroupEventsListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupEventsListHash() => r'7b06f09c059026edaecd615ac45e90c1134742f9';

/// Live events of [groupId] that are not deleted, newest first; empty when
/// the user is not in the group.

final class GroupEventsListFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<GroupEvent>>, String> {
  GroupEventsListFamily._()
    : super(
        retry: _noRetry,
        name: r'groupEventsListProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Live events of [groupId] that are not deleted, newest first; empty when
  /// the user is not in the group.

  GroupEventsListProvider call(String groupId) =>
      GroupEventsListProvider._(argument: groupId, from: this);

  @override
  String toString() => r'groupEventsListProvider';
}

/// Live event [eventId] of [groupId] (also once deleted).

@ProviderFor(eventById)
final eventByIdProvider = EventByIdFamily._();

/// Live event [eventId] of [groupId] (also once deleted).

final class EventByIdProvider
    extends
        $FunctionalProvider<
          AsyncValue<GroupEvent?>,
          GroupEvent?,
          Stream<GroupEvent?>
        >
    with $FutureModifier<GroupEvent?>, $StreamProvider<GroupEvent?> {
  /// Live event [eventId] of [groupId] (also once deleted).
  EventByIdProvider._({
    required EventByIdFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: _noRetry,
         name: r'eventByIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$eventByIdHash();

  @override
  String toString() {
    return r'eventByIdProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<GroupEvent?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<GroupEvent?> create(Ref ref) {
    final argument = this.argument as (String, String);
    return eventById(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is EventByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$eventByIdHash() => r'80f895a75e047fa9d5f79fe17a860f1df74371f2';

/// Live event [eventId] of [groupId] (also once deleted).

final class EventByIdFamily extends $Family
    with $FunctionalFamilyOverride<Stream<GroupEvent?>, (String, String)> {
  EventByIdFamily._()
    : super(
        retry: _noRetry,
        name: r'eventByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Live event [eventId] of [groupId] (also once deleted).

  EventByIdProvider call(String groupId, String eventId) =>
      EventByIdProvider._(argument: (groupId, eventId), from: this);

  @override
  String toString() => r'eventByIdProvider';
}

/// Live debts of the event [eventId], in any status.

@ProviderFor(eventDebts)
final eventDebtsProvider = EventDebtsFamily._();

/// Live debts of the event [eventId], in any status.

final class EventDebtsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LedgerMovement>>,
          List<LedgerMovement>,
          Stream<List<LedgerMovement>>
        >
    with
        $FutureModifier<List<LedgerMovement>>,
        $StreamProvider<List<LedgerMovement>> {
  /// Live debts of the event [eventId], in any status.
  EventDebtsProvider._({
    required EventDebtsFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: _noRetry,
         name: r'eventDebtsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$eventDebtsHash();

  @override
  String toString() {
    return r'eventDebtsProvider'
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
    return eventDebts(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is EventDebtsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$eventDebtsHash() => r'e3c737af361b39311079a173cd241233bcebaf2d';

/// Live debts of the event [eventId], in any status.

final class EventDebtsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<LedgerMovement>>,
          (String, String)
        > {
  EventDebtsFamily._()
    : super(
        retry: _noRetry,
        name: r'eventDebtsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Live debts of the event [eventId], in any status.

  EventDebtsProvider call(String groupId, String eventId) =>
      EventDebtsProvider._(argument: (groupId, eventId), from: this);

  @override
  String toString() => r'eventDebtsProvider';
}

/// The events of the active group with their progress, computed from the
/// live active movements Saldos already reads. `null` without a group.

@ProviderFor(eventsOverview)
final eventsOverviewProvider = EventsOverviewProvider._();

/// The events of the active group with their progress, computed from the
/// live active movements Saldos already reads. `null` without a group.

final class EventsOverviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<EventsOverview?>,
          EventsOverview?,
          FutureOr<EventsOverview?>
        >
    with $FutureModifier<EventsOverview?>, $FutureProvider<EventsOverview?> {
  /// The events of the active group with their progress, computed from the
  /// live active movements Saldos already reads. `null` without a group.
  EventsOverviewProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'eventsOverviewProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$eventsOverviewHash();

  @$internal
  @override
  $FutureProviderElement<EventsOverview?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<EventsOverview?> create(Ref ref) {
    return eventsOverview(ref);
  }
}

String _$eventsOverviewHash() => r'd7ba455a886d742953cdce2d8fc49d5f08b0cb9a';

/// The detail of the event [eventId] of [groupId]; `null` when it does not
/// exist.

@ProviderFor(eventDetail)
final eventDetailProvider = EventDetailFamily._();

/// The detail of the event [eventId] of [groupId]; `null` when it does not
/// exist.

final class EventDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<EventProgress?>,
          EventProgress?,
          FutureOr<EventProgress?>
        >
    with $FutureModifier<EventProgress?>, $FutureProvider<EventProgress?> {
  /// The detail of the event [eventId] of [groupId]; `null` when it does not
  /// exist.
  EventDetailProvider._({
    required EventDetailFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: _noRetry,
         name: r'eventDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$eventDetailHash();

  @override
  String toString() {
    return r'eventDetailProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<EventProgress?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<EventProgress?> create(Ref ref) {
    final argument = this.argument as (String, String);
    return eventDetail(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is EventDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$eventDetailHash() => r'cf1fa1b95c6004364e09474805ed8d0b4b45c8f7';

/// The detail of the event [eventId] of [groupId]; `null` when it does not
/// exist.

final class EventDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<EventProgress?>, (String, String)> {
  EventDetailFamily._()
    : super(
        retry: _noRetry,
        name: r'eventDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The detail of the event [eventId] of [groupId]; `null` when it does not
  /// exist.

  EventDetailProvider call(String groupId, String eventId) =>
      EventDetailProvider._(argument: (groupId, eventId), from: this);

  @override
  String toString() => r'eventDetailProvider';
}

/// Active members of [groupId] that can take part in an event: the user
/// first, then in order of arrival.

@ProviderFor(eventMemberUids)
final eventMemberUidsProvider = EventMemberUidsFamily._();

/// Active members of [groupId] that can take part in an event: the user
/// first, then in order of arrival.

final class EventMemberUidsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  /// Active members of [groupId] that can take part in an event: the user
  /// first, then in order of arrival.
  EventMemberUidsProvider._({
    required EventMemberUidsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'eventMemberUidsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$eventMemberUidsHash();

  @override
  String toString() {
    return r'eventMemberUidsProvider'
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
    return eventMemberUids(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is EventMemberUidsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$eventMemberUidsHash() => r'204d5c556c5053a5bef4f985ffc662cf511d71b7';

/// Active members of [groupId] that can take part in an event: the user
/// first, then in order of arrival.

final class EventMemberUidsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<String>>, String> {
  EventMemberUidsFamily._()
    : super(
        retry: null,
        name: r'eventMemberUidsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Active members of [groupId] that can take part in an event: the user
  /// first, then in order of arrival.

  EventMemberUidsProvider call(String groupId) =>
      EventMemberUidsProvider._(argument: groupId, from: this);

  @override
  String toString() => r'eventMemberUidsProvider';
}
