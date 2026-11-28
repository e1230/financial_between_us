import 'dart:developer' as developer;

import '../../balances/domain/movement_failure.dart';
import '../domain/event_edit_plan.dart';
import '../domain/event_progress.dart';
import '../domain/event_splitter.dart';
import '../domain/group_event.dart';
import '../domain/photo_draft.dart';
import 'event_photo_uploader.dart';
import 'events_repository.dart';

/// What saving an event did: its id and how many photos could not be
/// uploaded (the event is saved anyway).
typedef EventSaved = ({String id, int failedPhotos});

/// What the events screens do: work out the debts of an event and save it
/// with them.
class EventActions {
  EventActions(this.repository, this.uploader);

  final EventsRepository repository;
  final EventPhotoUploader uploader;

  /// Times an upload is tried before giving up on that photo.
  static const int uploadAttempts = 2;

  /// Uploads the local [photos] (twice at most each) and returns them as
  /// saved, keeping their marks, and how many failed.
  // DECISIÓN: a photo that cannot be uploaded does not stop the event: the
  // shares were already computed with its marks; the toast says so.
  Future<(List<EventPhoto>, int)> _upload(
    String groupId,
    List<PhotoDraft> photos,
  ) async {
    final saved = <EventPhoto>[];
    var failed = 0;
    for (final photo in photos) {
      final path = photo.localPath;
      if (photo.isUploaded || path == null) {
        saved.add(photo.toPhoto());
        continue;
      }
      EventPhoto? uploaded;
      for (var i = 0; i < uploadAttempts && uploaded == null; i++) {
        try {
          uploaded = await uploader.upload(path, groupId: groupId);
        } catch (error) {
          developer.log(
            'Photo upload failed',
            name: 'fbu.events',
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

  /// The debts [event] creates (see [EventSplitter.debtsOf]).
  static List<EventDebt> debtsOf(GroupEvent event) => EventSplitter.debtsOf(
    total: event.total,
    payers: event.payers,
    participants: event.participants,
  );

  /// Uploads [photos] and saves the new [event] with them and its debts.
  Future<EventSaved> create(
    GroupEvent event, {
    List<PhotoDraft> photos = const [],
  }) async {
    final (saved, failed) = await _upload(event.groupId, photos);
    final id = await repository.create(
      event.copyWith(photos: saved),
      debtsOf(event),
    );
    return (id: id, failedPhotos: failed);
  }

  /// [me], who created the event of [progress], saves its new version
  /// [event]; only the debts that change are rewritten (see
  /// [EventEditPlan]).
  /// Returns how many new photos could not be uploaded.
  Future<int> update({
    required EventProgress progress,
    required GroupEvent event,
    required String me,
    List<PhotoDraft>? photos,
  }) async {
    var saved = event.photos;
    var failed = 0;
    if (photos != null) {
      (saved, failed) = await _upload(event.groupId, photos);
    }
    await repository.update(
      before: progress.event,
      event: event.copyWith(photos: saved),
      plan: EventEditPlan.of(
        states: progress.states,
        target: debtsOf(event),
        author: progress.event.createdBy,
      ),
      uid: me,
    );
    return failed;
  }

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
