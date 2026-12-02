import 'dart:async';

import '../../balances/domain/ledger_movement.dart';
import '../../events/data/events_repository.dart';
import '../../events/domain/event_close_plan.dart';
import '../../events/domain/group_event.dart';
import '../domain/push_event.dart';
import 'notification_dispatcher.dart';

/// [EventsRepository] that, after creating an event, adding a section to it
/// or closing it, tells the people involved (through
/// [NotificationDispatcher]): creating tells its participants (the sections
/// written with it are not announced apart), adding a section tells the
/// people in it and closing tells those in its settlement. Everything else
/// goes straight through (the debts it writes are not announced one by one:
/// closing sends one notice per person with what they owe or are owed). The
/// notification is not awaited: the write is already done.
class NotifyingEventsRepository implements EventsRepository {
  NotifyingEventsRepository(this._inner, this._dispatcher);

  final EventsRepository _inner;
  final NotificationDispatcher _dispatcher;

  @override
  Stream<List<GroupEvent>> watchEvents(String groupId) =>
      _inner.watchEvents(groupId);

  @override
  Stream<GroupEvent?> watchEvent(String groupId, String eventId) =>
      _inner.watchEvent(groupId, eventId);

  @override
  Stream<List<EventSection>> watchSections(String groupId, String eventId) =>
      _inner.watchSections(groupId, eventId);

  @override
  Stream<List<LedgerMovement>> watchEventDebts(
    String groupId,
    String eventId,
  ) => _inner.watchEventDebts(groupId, eventId);

  @override
  Future<String> create(GroupEvent event, List<EventSection> sections) async {
    final id = await _inner.create(event, sections);
    unawaited(_dispatcher.notify(EventCreatedEvent(event.groupId, id)));
    return id;
  }

  @override
  Future<void> update({
    required GroupEvent before,
    required GroupEvent event,
    required String uid,
  }) => _inner.update(before: before, event: event, uid: uid);

  @override
  Future<String> addSection(EventSection section) async {
    final id = await _inner.addSection(section);
    unawaited(
      _dispatcher.notify(
        EventSectionAddedEvent(section.groupId, section.eventId, id),
      ),
    );
    return id;
  }

  @override
  Future<void> updateSection({
    required EventSection before,
    required EventSection section,
    required String uid,
  }) => _inner.updateSection(before: before, section: section, uid: uid);

  @override
  Future<void> deleteSection({
    required EventSection section,
    required String uid,
  }) => _inner.deleteSection(section: section, uid: uid);

  @override
  Future<void> reorderSections({
    required GroupEvent event,
    required List<EventSection> sections,
    required String uid,
  }) => _inner.reorderSections(event: event, sections: sections, uid: uid);

  @override
  Future<void> close({
    required GroupEvent event,
    required EventClosePlan plan,
    required String uid,
  }) async {
    await _inner.close(event: event, plan: plan, uid: uid);
    unawaited(_dispatcher.notify(EventClosedEvent(event.groupId, event.id)));
  }

  @override
  Future<void> reopen({required GroupEvent event, required String uid}) =>
      _inner.reopen(event: event, uid: uid);

  @override
  Future<void> delete({
    required GroupEvent event,
    required List<LedgerMovement> debts,
    required String uid,
  }) => _inner.delete(event: event, debts: debts, uid: uid);
}
