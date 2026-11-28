import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/data/cloudinary_providers.dart';
import '../../../core/data/firestore_providers.dart';
import '../../auth/data/auth_providers.dart';
import '../../balances/data/balances_providers.dart';
import '../../balances/domain/ledger_movement.dart';
import '../../groups/data/groups_providers.dart';
import '../../groups/domain/group.dart';
import '../../notifications/data/notifications_data_providers.dart';
import '../../notifications/data/notifying_events_repository.dart';
import '../domain/event_progress.dart';
import '../domain/group_event.dart';
import 'event_actions.dart';
import 'event_photo_uploader.dart';
import 'photo_crop.dart';
import 'price_reader.dart';
import 'events_repository.dart';

part 'events_providers.g.dart';

/// The events; creating one also tells the people in it.
@Riverpod(keepAlive: true)
EventsRepository eventsRepository(Ref ref) => NotifyingEventsRepository(
  FirestoreEventsRepository(ref.watch(firebaseFirestoreProvider)),
  ref.watch(notificationDispatcherProvider),
);

@Riverpod(keepAlive: true)
EventPhotoUploader eventPhotoUploader(Ref ref) =>
    CloudinaryEventPhotoUploader(ref.watch(cloudinaryImageUploaderProvider));

@Riverpod(keepAlive: true)
EventActions eventActions(Ref ref) => EventActions(
  ref.watch(eventsRepositoryProvider),
  ref.watch(eventPhotoUploaderProvider),
);

/// Sizes and crops the photo of the price editor.
@riverpod
PhotoProcessor photoProcessor(Ref ref) {
  final processor = DevicePhotoProcessor();
  ref.onDispose(processor.dispose);
  return processor;
}

/// Reads the prices marked on a photo; one recognizer while the editor is
/// open.
@riverpod
PriceReader priceReader(Ref ref) {
  final reader = MlKitPriceReader();
  ref.onDispose(reader.close);
  return reader;
}

/// Not retried on error: Firestore already reconnects by itself, a denied
/// read does not fix itself, and the screens offer "Reintentar".
Duration? _noRetry(int retryCount, Object error) => null;

/// Live events of [groupId] that are not deleted, newest first; empty when
/// the user is not in the group.
@Riverpod(retry: _noRetry)
Stream<List<GroupEvent>> groupEventsList(Ref ref, String groupId) async* {
  final group = await ref.watch(groupByIdProvider(groupId).future);
  if (group == null) {
    yield const [];
    return;
  }
  yield* ref.watch(eventsRepositoryProvider).watchEvents(groupId);
}

/// Live event [eventId] of [groupId] (also once deleted).
@Riverpod(retry: _noRetry)
Stream<GroupEvent?> eventById(Ref ref, String groupId, String eventId) =>
    ref.watch(eventsRepositoryProvider).watchEvent(groupId, eventId);

/// Live debts of the event [eventId], in any status.
@Riverpod(retry: _noRetry)
Stream<List<LedgerMovement>> eventDebts(
  Ref ref,
  String groupId,
  String eventId,
) => ref.watch(eventsRepositoryProvider).watchEventDebts(groupId, eventId);

/// The events tab: the active group, its open events (newest first) and
/// its closed ones.
final class EventsOverview {
  const EventsOverview({
    required this.group,
    required this.open,
    required this.closed,
  });

  final Group group;
  final List<EventProgress> open;
  final List<EventProgress> closed;

  bool get isEmpty => open.isEmpty && closed.isEmpty;
}

/// The events of the active group with their progress, computed from the
/// live active movements Saldos already reads. `null` without a group.
@Riverpod(retry: _noRetry)
Future<EventsOverview?> eventsOverview(Ref ref) async {
  final user = await ref.watch(authStateChangesProvider.future);
  final group = await ref.watch(activeGroupProvider.future);
  if (user == null || group == null) return null;
  final events = await ref.watch(groupEventsListProvider(group.id).future);
  final movements = await ref.watch(groupMovementsProvider(group.id).future);
  final open = <EventProgress>[];
  final closed = <EventProgress>[];
  for (final event in events) {
    final progress = EventProgress.of(
      event: event,
      movements: movements,
      me: user.uid,
    );
    (progress.isOpen ? open : closed).add(progress);
  }
  return EventsOverview(group: group, open: open, closed: closed);
}

/// The detail of the event [eventId] of [groupId]; `null` when it does not
/// exist.
@Riverpod(retry: _noRetry)
Future<EventProgress?> eventDetail(
  Ref ref,
  String groupId,
  String eventId,
) async {
  final user = await ref.watch(authStateChangesProvider.future);
  final event = await ref.watch(eventByIdProvider(groupId, eventId).future);
  if (event == null) return null;
  final movements = await ref.watch(groupMovementsProvider(groupId).future);
  final debts = await ref.watch(eventDebtsProvider(groupId, eventId).future);
  return EventProgress.of(
    event: event,
    movements: movements,
    me: user?.uid ?? '',
    allDebts: debts,
  );
}

/// Active members of [groupId] that can take part in an event: the user
/// first, then in order of arrival.
@riverpod
Future<List<String>> eventMemberUids(Ref ref, String groupId) async {
  final user = await ref.watch(authStateChangesProvider.future);
  final group = await ref.watch(groupByIdProvider(groupId).future);
  if (user == null || group == null) return const [];
  final me = user.uid;
  return [
    if (group.memberUids.contains(me)) me,
    for (final uid in group.memberUids)
      if (uid != me) uid,
  ];
}
