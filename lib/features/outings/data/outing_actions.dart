import 'dart:developer' as developer;

import '../../balances/domain/movement_failure.dart';
import '../domain/outing_edit_plan.dart';
import '../domain/outing_progress.dart';
import '../domain/outing_splitter.dart';
import '../domain/group_outing.dart';
import '../domain/photo_draft.dart';
import 'outing_photo_uploader.dart';
import 'outings_repository.dart';

/// What saving an outing did: its id and how many photos could not be
/// uploaded (the outing is saved anyway).
typedef OutingSaved = ({String id, int failedPhotos});

/// What the outings screens do: work out the debts of an outing and save it
/// with them.
class OutingActions {
  OutingActions(this.repository, this.uploader);

  final OutingsRepository repository;
  final OutingPhotoUploader uploader;

  /// Times an upload is tried before giving up on that photo.
  static const int uploadAttempts = 2;

  /// Uploads the local [photos] (twice at most each) and returns them as
  /// saved, keeping their marks, and how many failed.
  // DECISIÓN: a photo that cannot be uploaded does not stop the outing: the
  // shares were already computed with its marks; the toast says so.
  Future<(List<OutingPhoto>, int)> _upload(
    String groupId,
    List<PhotoDraft> photos,
  ) async {
    final saved = <OutingPhoto>[];
    var failed = 0;
    for (final photo in photos) {
      final path = photo.localPath;
      if (photo.isUploaded || path == null) {
        saved.add(photo.toPhoto());
        continue;
      }
      OutingPhoto? uploaded;
      for (var i = 0; i < uploadAttempts && uploaded == null; i++) {
        try {
          uploaded = await uploader.upload(path, groupId: groupId);
        } catch (error) {
          developer.log(
            'Photo upload failed',
            name: 'fbu.outings',
            error: error,
          );
        }
      }
      if (uploaded == null) {
        failed++;
      } else {
        saved.add(
          photo.toPhoto(
            url: uploaded.url,
            width: uploaded.width == 0 ? null : uploaded.width,
            height: uploaded.height == 0 ? null : uploaded.height,
            bytes: uploaded.bytes,
          ),
        );
      }
    }
    return (saved, failed);
  }

  /// The debts [outing] creates (see [OutingSplitter.debtsOf]).
  static List<OutingDebt> debtsOf(GroupOuting outing) => OutingSplitter.debtsOf(
    total: outing.total,
    payers: outing.payers,
    participants: outing.participants,
  );

  /// Uploads [photos] and saves the new [outing] with them and its debts.
  Future<OutingSaved> create(
    GroupOuting outing, {
    List<PhotoDraft> photos = const [],
  }) async {
    final (saved, failed) = await _upload(outing.groupId, photos);
    final id = await repository.create(
      outing.copyWith(photos: saved),
      debtsOf(outing),
    );
    return (id: id, failedPhotos: failed);
  }

  /// [me], who created the outing of [progress], saves its new version
  /// [outing]; only the debts that change are rewritten (see
  /// [OutingEditPlan]).
  /// Returns how many new photos could not be uploaded.
  Future<int> update({
    required OutingProgress progress,
    required GroupOuting outing,
    required String me,
    List<PhotoDraft>? photos,
  }) async {
    var saved = outing.photos;
    var failed = 0;
    if (photos != null) {
      (saved, failed) = await _upload(outing.groupId, photos);
    }
    await repository.update(
      before: progress.outing,
      outing: outing.copyWith(photos: saved),
      plan: OutingEditPlan.of(
        states: progress.states,
        target: debtsOf(outing),
        author: progress.outing.createdBy,
      ),
      uid: me,
    );
    return failed;
  }

  /// [me], who created the outing of [progress], deletes it while nobody
  /// has paid anything of it.
  Future<void> delete({required OutingProgress progress, required String me}) {
    if (!progress.canDelete || progress.outing.createdBy != me) {
      throw const MovementNotAllowed();
    }
    return repository.delete(
      outing: progress.outing,
      // Debts linked by hand by someone else are theirs to delete.
      debts: [
        for (final d in progress.activeDebts)
          if (d.createdBy == me) d,
      ],
      uid: me,
    );
  }
}
