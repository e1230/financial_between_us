// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'events_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The events; closing one also tells the people in it.

@ProviderFor(eventsRepository)
final eventsRepositoryProvider = EventsRepositoryProvider._();

/// The events; closing one also tells the people in it.

final class EventsRepositoryProvider
    extends
        $FunctionalProvider<
          EventsRepository,
          EventsRepository,
          EventsRepository
        >
    with $Provider<EventsRepository> {
  /// The events; closing one also tells the people in it.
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

/// Uploads the photos of events and of their sections to Cloudinary,
/// folder `fbu/events/{groupId}`.

@ProviderFor(eventPhotoUploader)
final eventPhotoUploaderProvider = EventPhotoUploaderProvider._();

/// Uploads the photos of events and of their sections to Cloudinary,
/// folder `fbu/events/{groupId}`.

final class EventPhotoUploaderProvider
    extends
        $FunctionalProvider<
          OutingPhotoUploader,
          OutingPhotoUploader,
          OutingPhotoUploader
        >
    with $Provider<OutingPhotoUploader> {
  /// Uploads the photos of events and of their sections to Cloudinary,
  /// folder `fbu/events/{groupId}`.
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
  $ProviderElement<OutingPhotoUploader> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  OutingPhotoUploader create(Ref ref) {
    return eventPhotoUploader(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OutingPhotoUploader value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OutingPhotoUploader>(value),
    );
  }
}

String _$eventPhotoUploaderHash() =>
    r'aa7a3f1b23a1fdc8491dc25d02dee130a9e520d4';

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

/// Live sections of the event [eventId], in order.

@ProviderFor(eventSections)
final eventSectionsProvider = EventSectionsFamily._();

/// Live sections of the event [eventId], in order.

final class EventSectionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<EventSection>>,
          List<EventSection>,
          Stream<List<EventSection>>
        >
    with
        $FutureModifier<List<EventSection>>,
        $StreamProvider<List<EventSection>> {
  /// Live sections of the event [eventId], in order.
  EventSectionsProvider._({
    required EventSectionsFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: _noRetry,
         name: r'eventSectionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$eventSectionsHash();

  @override
  String toString() {
    return r'eventSectionsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<EventSection>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<EventSection>> create(Ref ref) {
    final argument = this.argument as (String, String);
    return eventSections(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is EventSectionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$eventSectionsHash() => r'9fba23c9bc79ead83eeb9cf1ce3415b901d9086d';

/// Live sections of the event [eventId], in order.

final class EventSectionsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<EventSection>>,
          (String, String)
        > {
  EventSectionsFamily._()
    : super(
        retry: _noRetry,
        name: r'eventSectionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Live sections of the event [eventId], in order.

  EventSectionsProvider call(String groupId, String eventId) =>
      EventSectionsProvider._(argument: (groupId, eventId), from: this);

  @override
  String toString() => r'eventSectionsProvider';
}

/// Live debts of the settlement of the event [eventId], in any status.

@ProviderFor(eventDebts)
final eventDebtsProvider = EventDebtsFamily._();

/// Live debts of the settlement of the event [eventId], in any status.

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
  /// Live debts of the settlement of the event [eventId], in any status.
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

/// Live debts of the settlement of the event [eventId], in any status.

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

  /// Live debts of the settlement of the event [eventId], in any status.

  EventDebtsProvider call(String groupId, String eventId) =>
      EventDebtsProvider._(argument: (groupId, eventId), from: this);

  @override
  String toString() => r'eventDebtsProvider';
}

/// The events of the active group with their progress, computed from their
/// sections and the live active movements Saldos already reads. `null`
/// without a group.

@ProviderFor(eventsOverview)
final eventsOverviewProvider = EventsOverviewProvider._();

/// The events of the active group with their progress, computed from their
/// sections and the live active movements Saldos already reads. `null`
/// without a group.

final class EventsOverviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<EventsOverview?>,
          EventsOverview?,
          FutureOr<EventsOverview?>
        >
    with $FutureModifier<EventsOverview?>, $FutureProvider<EventsOverview?> {
  /// The events of the active group with their progress, computed from their
  /// sections and the live active movements Saldos already reads. `null`
  /// without a group.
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

String _$eventsOverviewHash() => r'55dec8e880cd5f86b166d7e3323a123377e9f4f9';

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

String _$eventDetailHash() => r'1ffde259bd0dabbae51b948679bd445ff8986e07';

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
