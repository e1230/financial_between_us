import '../../outings/domain/group_outing.dart';

/// Outings of a group that a debt can belong to ("Registrar deuda"). The
/// outings module implements it (`OutingsRepository`).
abstract interface class GroupOutingsRepository {
  /// Outings of [groupId] that are not deleted, newest first.
  Stream<List<GroupOuting>> watch(String groupId);
}
