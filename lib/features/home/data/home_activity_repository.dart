import 'dart:async';

import '../../balances/data/group_events_repository.dart';
import '../../balances/data/movements_repository.dart';
import '../../balances/domain/ledger_movement.dart';
import '../../events/domain/group_event.dart';
import '../domain/activity_period.dart';
import '../domain/activity_series_builder.dart';

/// Money activity of the user in a group over time: the Home chart. The
/// UI only depends on this interface. ("Últimos movimientos" comes from the
/// real movements, see `recentMovementsProvider`.)
abstract interface class HomeActivityRepository {
  /// What [uid] paid, is owed and owes in [groupId] along [period].
  Stream<ActivitySeries> watchSeries({
    required String groupId,
    required String uid,
    required ActivityPeriod period,
  });
}

/// The chart computed from the live active movements of the group (the
/// same stream the balances use) and, for "Pagado", what the user put to
/// pay the bill of each event; recomputed on every change: balances are
/// computed, never stored.
// TODO: if the volume grows, use aggregates.
class MovementsHomeActivityRepository implements HomeActivityRepository {
  MovementsHomeActivityRepository(
    this._movements, {
    this._events,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final MovementsRepository _movements;
  final GroupEventsRepository? _events;
  final DateTime Function() _clock;

  @override
  Stream<ActivitySeries> watchSeries({
    required String groupId,
    required String uid,
    required ActivityPeriod period,
  }) {
    ActivitySeries series(
      List<LedgerMovement> movements,
      List<GroupEvent> events,
    ) => activitySeriesOf(
      uid: uid,
      movements: movements,
      period: period,
      now: _clock(),
      billsPaid: [
        for (final e in events)
          if (e.paidBy(uid) > 0) (date: e.date, amount: e.paidBy(uid)),
      ],
    );

    final events = _events;
    if (events == null) {
      return _movements
          .watchGroup(groupId)
          .map((movements) => series(movements, const []));
    }
    return _latest(
      _movements.watchGroup(groupId),
      events.watch(groupId),
      series,
    );
  }
}

/// The latest values of [a] and [b] combined, once both have one.
Stream<R> _latest<A, B, R>(Stream<A> a, Stream<B> b, R Function(A, B) combine) {
  late final StreamController<R> controller;
  StreamSubscription<A>? subA;
  StreamSubscription<B>? subB;
  A? lastA;
  B? lastB;
  var hasA = false;
  var hasB = false;
  void emit() {
    if (hasA && hasB) controller.add(combine(lastA as A, lastB as B));
  }

  controller = StreamController<R>(
    onListen: () {
      subA = a.listen((v) {
        lastA = v;
        hasA = true;
        emit();
      }, onError: controller.addError);
      subB = b.listen((v) {
        lastB = v;
        hasB = true;
        emit();
      }, onError: controller.addError);
    },
    onCancel: () async {
      await subA?.cancel();
      await subB?.cancel();
    },
  );
  return controller.stream;
}
