import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/data/cloudinary_providers.dart';
import '../../../core/data/firestore_providers.dart';
import '../../auth/data/auth_providers.dart';
import '../../balances/data/balances_providers.dart';
import '../../balances/domain/ledger_movement.dart';
import '../../groups/data/groups_providers.dart';
import '../../groups/domain/group.dart';
import '../../notifications/data/notifications_data_providers.dart';
import '../../notifications/data/notifying_outings_repository.dart';
import '../domain/outing_progress.dart';
import '../domain/group_outing.dart';
import 'outing_actions.dart';
import 'outing_photo_uploader.dart';
import 'photo_crop.dart';
import 'price_reader.dart';
import 'outings_repository.dart';

part 'outings_providers.g.dart';

/// The outings; creating one also tells the people in it.
@Riverpod(keepAlive: true)
OutingsRepository outingsRepository(Ref ref) => NotifyingOutingsRepository(
  FirestoreOutingsRepository(ref.watch(firebaseFirestoreProvider)),
  ref.watch(notificationDispatcherProvider),
);

@Riverpod(keepAlive: true)
OutingPhotoUploader outingPhotoUploader(Ref ref) =>
    CloudinaryOutingPhotoUploader(
      ref.watch(cloudinaryImageUploaderProvider),
      folderOf: (groupId) => 'fbu/outings/$groupId',
    );

@Riverpod(keepAlive: true)
OutingActions outingActions(Ref ref) => OutingActions(
  ref.watch(outingsRepositoryProvider),
  ref.watch(outingPhotoUploaderProvider),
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

/// Live outings of [groupId] that are not deleted, newest first; empty when
/// the user is not in the group.
@Riverpod(retry: _noRetry)
Stream<List<GroupOuting>> groupOutingsList(Ref ref, String groupId) async* {
  final group = await ref.watch(groupByIdProvider(groupId).future);
  if (group == null) {
    yield const [];
    return;
  }
  yield* ref.watch(outingsRepositoryProvider).watchOutings(groupId);
}

/// Live outing [outingId] of [groupId] (also once deleted).
@Riverpod(retry: _noRetry)
Stream<GroupOuting?> outingById(Ref ref, String groupId, String outingId) =>
    ref.watch(outingsRepositoryProvider).watchOuting(groupId, outingId);

/// Live debts of the outing [outingId], in any status.
@Riverpod(retry: _noRetry)
Stream<List<LedgerMovement>> outingDebts(
  Ref ref,
  String groupId,
  String outingId,
) => ref.watch(outingsRepositoryProvider).watchOutingDebts(groupId, outingId);

/// The outings tab: the active group, its open outings (newest first) and
/// its closed ones.
final class OutingsOverview {
  const OutingsOverview({
    required this.group,
    required this.open,
    required this.closed,
  });

  final Group group;
  final List<OutingProgress> open;
  final List<OutingProgress> closed;

  bool get isEmpty => open.isEmpty && closed.isEmpty;
}

/// The outings of the active group with their progress, computed from the
/// live active movements Saldos already reads. `null` without a group.
@Riverpod(retry: _noRetry)
Future<OutingsOverview?> outingsOverview(Ref ref) async {
  final user = await ref.watch(authStateChangesProvider.future);
  final group = await ref.watch(activeGroupProvider.future);
  if (user == null || group == null) return null;
  final outings = await ref.watch(groupOutingsListProvider(group.id).future);
  final movements = await ref.watch(groupMovementsProvider(group.id).future);
  final open = <OutingProgress>[];
  final closed = <OutingProgress>[];
  for (final outing in outings) {
    final progress = OutingProgress.of(
      outing: outing,
      movements: movements,
      me: user.uid,
    );
    (progress.isOpen ? open : closed).add(progress);
  }
  return OutingsOverview(group: group, open: open, closed: closed);
}

/// The detail of the outing [outingId] of [groupId]; `null` when it does not
/// exist.
@Riverpod(retry: _noRetry)
Future<OutingProgress?> outingDetail(
  Ref ref,
  String groupId,
  String outingId,
) async {
  final user = await ref.watch(authStateChangesProvider.future);
  final outing = await ref.watch(outingByIdProvider(groupId, outingId).future);
  if (outing == null) return null;
  final movements = await ref.watch(groupMovementsProvider(groupId).future);
  final debts = await ref.watch(outingDebtsProvider(groupId, outingId).future);
  return OutingProgress.of(
    outing: outing,
    movements: movements,
    me: user?.uid ?? '',
    allDebts: debts,
  );
}

/// Active members of [groupId] that can take part in an outing: the user
/// first, then in order of arrival.
@riverpod
Future<List<String>> outingMemberUids(Ref ref, String groupId) async {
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
