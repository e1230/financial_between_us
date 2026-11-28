import 'dart:async';

import '../../balances/domain/ledger_movement.dart';
import '../../events/data/events_repository.dart';
import '../../events/domain/event_edit_plan.dart';
import '../../events/domain/event_splitter.dart';
import '../../events/domain/group_event.dart';
import '../domain/push_event.dart';
import 'notification_dispatcher.dart';

/// [EventsRepository] that, after creating an event, tells the people in
/// it (through [NotificationDispatcher]). Everything else goes straight
/// through. The notification is not awaited: the write is already done.
class NotifyingEventsRepository implements EventsRepository {
  NotifyingEventsRepository(this._inner, this._dispatcher);

  final EventsRepository _inner;
  final NotificationDispatcher _dispatcher;

  @override
  Stream<List<GroupEvent>> watch(String groupId) => _inner.watch(groupId);

  @override
  Stream<List<GroupEvent>> watchEvents(String groupId) =>
      _inner.watchEvents(groupId);

  @override
  Stream<GroupEvent?> watchEvent(String groupId, String eventId) =>
      _inner.watchEvent(groupId, eventId);

  @override
  Stream<List<LedgerMovement>> watchEventDebts(
    String groupId,
    String eventId,
  ) => _inner.watchEventDebts(groupId, eventId);

  @override
  Future<String> create(GroupEvent event, List<EventDebt> debts) async {
    final id = await _inner.create(event, debts);
    unawaited(_dispatcher.notify(EventCreatedEvent(event.groupId, id)));
    return id;
  }

  // TODO: tell the people in it when an event is edited or deleted.
  @override
  Future<void> update({
    required GroupEvent before,
    required GroupEvent event,
    required EventEditPlan plan,
    required String uid,
  }) => _inner.update(before: before, event: event, plan: plan, uid: uid);

  @override
  Future<void> delete({
    required GroupEvent event,
    required List<LedgerMovement> debts,
    required String uid,
  }) => _inner.delete(event: event, debts: debts, uid: uid);
}
