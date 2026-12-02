import '../../balances/domain/movement_failure.dart';
import '../../outings/data/outing_photo_uploader.dart';
import '../../outings/data/photo_uploads.dart';
import '../../outings/domain/bill_draft.dart';
import '../../outings/domain/photo_draft.dart';
import '../domain/event_progress.dart';
import '../domain/group_event.dart';
import 'events_repository.dart';

/// What saving an event did: its id and how many photos could not be
/// uploaded (it is saved anyway).
typedef EventSaved = ({String id, int failedPhotos});

/// A section of the form "Nuevo evento", still in memory.
typedef SectionInput = ({BillDraft draft, List<String> members});

/// What the events screens do: upload photos, work out the sections and the
/// payments of the settlement, and save them.
class EventActions {
  EventActions(this.repository, this.uploader);

  final EventsRepository repository;
  final OutingPhotoUploader uploader;

  static const String _log = 'fbu.events';

  /// Uploads the photos of [event] and of each of [sections] and saves the
  /// new event with its sections, written by `event.createdBy`.
  Future<EventSaved> create(
    GroupEvent event, {
    List<PhotoDraft> photos = const [],
    List<SectionInput> sections = const [],
  }) async {
    var failed = 0;
    final (eventPhotos, eventFailed) = await uploadPhotoDrafts(
      uploader,
      event.groupId,
      photos,
      logName: _log,
    );
    failed += eventFailed;
    final built = <EventSection>[];
    for (final (i, input) in sections.indexed) {
      final (sectionPhotos, sectionFailed) = await uploadPhotoDrafts(
        uploader,
        event.groupId,
        input.draft.photos,
        logName: _log,
      );
      failed += sectionFailed;
      built.add(
        input.draft
            .toSection(
              id: '',
              eventId: '',
              groupId: event.groupId,
              createdBy: event.createdBy,
              members: input.members,
              order: i,
            )
            .copyWith(photos: sectionPhotos),
      );
    }
    final id = await repository.create(
      event.copyWith(photos: eventPhotos),
      built,
    );
    return (id: id, failedPhotos: failed);
  }

  /// [me], who created the event of [progress], saves its new version
  /// [event]. Returns how many new photos could not be uploaded.
  Future<int> update({
    required EventProgress progress,
    required GroupEvent event,
    required String me,
    List<PhotoDraft>? photos,
  }) async {
    if (!progress.canEdit || progress.event.createdBy != me) {
      throw const MovementNotAllowed();
    }
    var saved = event.photos;
    var failed = 0;
    if (photos != null) {
      (saved, failed) = await uploadPhotoDrafts(
        uploader,
        event.groupId,
        photos,
        logName: _log,
      );
    }
    await repository.update(
      before: progress.event,
      event: event.copyWith(photos: saved),
      uid: me,
    );
    return failed;
  }

  /// [me], who is in the event of [progress], adds the section [draft] at
  /// the end. Returns its id and how many photos could not be uploaded.
  Future<EventSaved> addSection({
    required EventProgress progress,
    required BillDraft draft,
    required List<String> members,
    required String me,
  }) async {
    if (!progress.canAddSection(me)) throw const MovementNotAllowed();
    final event = progress.event;
    final (photos, failed) = await uploadPhotoDrafts(
      uploader,
      event.groupId,
      draft.photos,
      logName: _log,
    );
    final order = progress.sections.fold(
      0,
      (next, s) => s.order >= next ? s.order + 1 : next,
    );
    final id = await repository.addSection(
      draft
          .toSection(
            id: '',
            eventId: event.id,
            groupId: event.groupId,
            createdBy: me,
            members: members,
            order: order,
          )
          .copyWith(photos: photos),
    );
    return (id: id, failedPhotos: failed);
  }

  /// [me] saves the new version [draft] of [section] (who added it, or the
  /// author of the event). Returns how many new photos could not be
  /// uploaded.
  Future<int> updateSection({
    required EventProgress progress,
    required EventSection section,
    required BillDraft draft,
    required List<String> members,
    required String me,
  }) async {
    if (!progress.canEditSection(me, section)) {
      throw const MovementNotAllowed();
    }
    final (photos, failed) = await uploadPhotoDrafts(
      uploader,
      section.groupId,
      draft.photos,
      logName: _log,
    );
    await repository.updateSection(
      before: section,
      section: draft
          .toSection(
            id: section.id,
            eventId: section.eventId,
            groupId: section.groupId,
            createdBy: section.createdBy,
            members: members,
            order: section.order,
          )
          .copyWith(photos: photos),
      uid: me,
    );
    return failed;
  }

  Future<void> deleteSection({
    required EventProgress progress,
    required EventSection section,
    required String me,
  }) {
    if (!progress.canEditSection(me, section)) {
      throw const MovementNotAllowed();
    }
    return repository.deleteSection(section: section, uid: me);
  }

  /// The author puts the sections in the order of [sections].
  Future<void> reorderSections({
    required EventProgress progress,
    required List<EventSection> sections,
    required String me,
  }) {
    if (!progress.canEdit) throw const MovementNotAllowed();
    return repository.reorderSections(
      event: progress.event,
      sections: sections,
      uid: me,
    );
  }

  /// The author closes the event: its payments go to Saldos (see
  /// `EventClosePlan`). Returns how many payments the settlement has.
  Future<int> close({
    required EventProgress progress,
    required String me,
  }) async {
    if (!progress.canClose) throw const MovementNotAllowed();
    await repository.close(event: progress.event, plan: progress.plan, uid: me);
    return progress.plan.transferCount;
  }

  /// The author reopens the closed event.
  Future<void> reopen({required EventProgress progress, required String me}) {
    if (!progress.canReopen) throw const MovementNotAllowed();
    return repository.reopen(event: progress.event, uid: me);
  }

  /// The author deletes the event while nobody has paid anything of it.
  Future<void> delete({required EventProgress progress, required String me}) {
    if (!progress.canDelete || progress.event.createdBy != me) {
      throw const MovementNotAllowed();
    }
    return repository.delete(
      event: progress.event,
      debts: [
        for (final s in progress.states.values)
          if (s.debt.createdBy == me) s.debt,
      ],
      uid: me,
    );
  }
}
