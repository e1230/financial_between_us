import '../../balances/domain/movement_failure.dart';
import '../domain/event_edit_plan.dart';
import '../domain/event_progress.dart';
import '../domain/event_splitter.dart';
import '../domain/group_event.dart';
import 'events_repository.dart';

/// What the events screens do: work out the debts of an event and save it
/// with them.
class EventActions {
  EventActions(this.repository);

  final EventsRepository repository;

  /// The debts [event] creates (see [EventSplitter.debtsOf]).
  static List<EventDebt> debtsOf(GroupEvent event) => EventSplitter.debtsOf(
    total: event.total,
    payers: event.payers,
    participants: event.participants,
  );

  /// Saves the new [event] and its debts; returns its id.
  Future<String> create(GroupEvent event) =>
      repository.create(event, debtsOf(event));

  /// [me], who created the event of [progress], saves its new version
  /// [event]; only the debts that change are rewritten (see
  /// [EventEditPlan]).
  Future<void> update({
    required EventProgress progress,
    required GroupEvent event,
    required String me,
  }) => repository.update(
    before: progress.event,
    event: event,
    plan: EventEditPlan.of(
      states: progress.states,
      target: debtsOf(event),
      author: progress.event.createdBy,
    ),
    uid: me,
  );

  /// [me], who created the event of [progress], deletes it while nobody
  /// has paid anything of it.
  Future<void> delete({required EventProgress progress, required String me}) {
    if (!progress.canDelete || progress.event.createdBy != me) {
      throw const MovementNotAllowed();
    }
    return repository.delete(
      event: progress.event,
      // Debts linked by hand by someone else are theirs to delete.
      debts: [
        for (final d in progress.activeDebts)
          if (d.createdBy == me) d,
      ],
      uid: me,
    );
  }
}
