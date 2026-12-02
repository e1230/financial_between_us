import 'dart:async';

import '../../balances/domain/ledger_movement.dart';
import '../../outings/data/outings_repository.dart';
import '../../outings/domain/outing_edit_plan.dart';
import '../../outings/domain/outing_splitter.dart';
import '../../outings/domain/group_outing.dart';
import '../domain/push_event.dart';
import 'notification_dispatcher.dart';

/// [OutingsRepository] that, after creating an outing, tells the people in
/// it (through [NotificationDispatcher]). Everything else goes straight
/// through. The notification is not awaited: the write is already done.
class NotifyingOutingsRepository implements OutingsRepository {
  NotifyingOutingsRepository(this._inner, this._dispatcher);

  final OutingsRepository _inner;
  final NotificationDispatcher _dispatcher;

  @override
  Stream<List<GroupOuting>> watch(String groupId) => _inner.watch(groupId);

  @override
  Stream<List<GroupOuting>> watchOutings(String groupId) =>
      _inner.watchOutings(groupId);

  @override
  Stream<GroupOuting?> watchOuting(String groupId, String outingId) =>
      _inner.watchOuting(groupId, outingId);

  @override
  Stream<List<LedgerMovement>> watchOutingDebts(
    String groupId,
    String outingId,
  ) => _inner.watchOutingDebts(groupId, outingId);

  @override
  Future<String> create(GroupOuting outing, List<OutingDebt> debts) async {
    final id = await _inner.create(outing, debts);
    unawaited(_dispatcher.notify(OutingCreatedEvent(outing.groupId, id)));
    return id;
  }

  // TODO: tell the people in it when an outing is edited or deleted.
  @override
  Future<void> update({
    required GroupOuting before,
    required GroupOuting outing,
    required OutingEditPlan plan,
    required String uid,
  }) => _inner.update(before: before, outing: outing, plan: plan, uid: uid);

  @override
  Future<void> delete({
    required GroupOuting outing,
    required List<LedgerMovement> debts,
    required String uid,
  }) => _inner.delete(outing: outing, debts: debts, uid: uid);
}
