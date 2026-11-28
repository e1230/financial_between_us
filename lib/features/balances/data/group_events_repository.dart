import '../../events/domain/group_event.dart';

/// Events of a group that a debt can belong to ("Registrar deuda"). The
/// events module implements it (`EventsRepository`).
abstract interface class GroupEventsRepository {
  /// Events of [groupId] that are not deleted, newest first.
  Stream<List<GroupEvent>> watch(String groupId);
}
