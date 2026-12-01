import '../../../contacts/domain/contact_party.dart';
import '../../../profile/domain/user_profile.dart';
import '../../domain/event_splitter.dart';
import '../../domain/group_event.dart';
import '../../domain/photo_draft.dart';
import '../../domain/photo_marks.dart';
import '../events_metrics.dart';

/// A guest of the draft: a contact of the author (a person without an
/// account), with the name and color the event keeps for them.
final class DraftGuest {
  const DraftGuest({
    required this.uid,
    required this.name,
    required this.colorValue,
  });

  /// `contact:{id}` (see [ContactParty]).
  final String uid;
  final String name;
  final int colorValue;

  UserProfile get asProfile =>
      ContactParty.profileOf(partyId: uid, name: name, colorValue: colorValue);
}

/// What the event form holds while it is being filled. Immutable: every
/// change makes a new draft.
final class EventDraft {
  const EventDraft({
    required this.date,
    required this.singlePayer,
    this.name = '',
    this.description = '',
    this.total,
    this.splitPayers = const [],
    this.checked = const [],
    this.fixed = const {},
    this.notes = const {},
    this.photos = const [],
    this.guests = const [],
  });

  /// A new event of [me]: they paid everything and only they are checked.
  factory EventDraft.newFor(String me, {required DateTime now}) =>
      EventDraft(date: now, singlePayer: me, checked: [me]);

  /// The draft of an existing [event], to edit it.
  factory EventDraft.of(GroupEvent event) => EventDraft(
    name: event.name,
    description: event.description,
    total: event.total,
    date: event.date,
    singlePayer: event.payers.length == 1 ? event.payers.single.uid : null,
    splitPayers: event.payers.length == 1 ? const [] : event.payers,
    checked: [for (final p in event.participants) p.uid],
    fixed: {
      for (final p in event.participants)
        if (p.fixed) p.uid: p.share,
    },
    notes: {for (final p in event.participants) p.uid: ?p.note},
    photos: [for (final p in event.photos) PhotoDraft.of(p)],
    guests: [
      for (final p in event.guests)
        DraftGuest(
          uid: p.uid,
          name: p.name ?? '',
          colorValue: p.colorValue ?? UserProfile.defaultColorValue,
        ),
    ],
  );

  /// At most this many photos per event.
  static const int maxPhotos = 4;

  final String name;
  final String description;

  /// Whole pesos, or `null` while empty.
  final int? total;
  final DateTime date;

  /// Who paid everything, or `null` when several people paid
  /// ([splitPayers]).
  final String? singlePayer;
  final List<EventPayer> splitPayers;

  /// Uids of the participants (any order; [split] follows the members).
  final List<String> checked;

  /// Shares set by hand, by uid.
  final Map<String, int> fixed;

  /// Notes of the shares set by hand, by uid.
  final Map<String, String> notes;

  /// The photos, the cover first, with the prices marked on them.
  final List<PhotoDraft> photos;

  /// People without an account who take part, in the order they were
  /// added. They are always in [checked]; removing them is [removeGuest].
  final List<DraftGuest> guests;

  /// [uid] is a guest of the draft.
  bool isGuest(String uid) => guests.any((g) => g.uid == uid);

  /// Profiles of the guests, for `EventGuestsScope`.
  Map<String, UserProfile> get guestProfiles => {
    for (final g in guests) g.uid: g.asProfile,
  };

  /// Adds [guest] (they take part right away).
  EventDraft addGuest(DraftGuest guest) => isGuest(guest.uid)
      ? this
      : copyWith(guests: [...guests, guest], checked: [...checked, guest.uid]);

  /// Removes the guest [uid] (and their share set by hand).
  EventDraft removeGuest(String uid) => copyWith(
    guests: [
      for (final g in guests)
        if (g.uid != uid) g,
    ],
    checked: [...checked]..remove(uid),
    fixed: {...fixed}..remove(uid),
    notes: {...notes}..remove(uid),
  );

  /// Whole pesos marked on the photos per person.
  Map<String, int> get consumed =>
      consumedByPerson([for (final p in photos) p.asPhoto]);

  /// How many boxes each person has on the photos.
  Map<String, int> get marksCount =>
      marksCountByPerson([for (final p in photos) p.asPhoto]);

  /// Whole pesos of every box on the photos.
  int get markedTotal => consumed.values.fold(0, (sum, v) => sum + v);

  /// [uid] has prices marked on a photo (and cannot be unchecked).
  bool hasMarks(String uid) => (consumed[uid] ?? 0) > 0;

  /// Who paid and how much.
  List<EventPayer> get payers => switch (singlePayer) {
    final uid? => [EventPayer(uid: uid, amount: total ?? 0)],
    null => splitPayers,
  };

  bool isChecked(String uid) => checked.contains(uid);

  bool get hasFixed => fixed.keys.any(checked.contains);

  /// The shares, with participants in the order of [members].
  EventSplit split(List<String> members) => EventSplitter.split(
    total: total ?? 0,
    payers: payers,
    participants: [
      for (final uid in [
        ...members.where(checked.contains),
        ...checked.where((uid) => !members.contains(uid)),
      ])
        SplitParticipant(uid: uid, fixedShare: fixed[uid], note: notes[uid]),
    ],
    consumed: consumed,
  );

  /// Error of the name, or `null` when it is fine (or still empty).
  NameIssue? get nameIssue {
    final length = name.trim().length;
    if (length == 0) return NameIssue.required;
    if (length < EventsMetrics.nameMin) return NameIssue.tooShort;
    if (length > EventsMetrics.nameMax) return NameIssue.tooLong;
    return null;
  }

  /// Ready to be saved.
  bool isValid(List<String> members) =>
      nameIssue == null &&
      description.trim().length <= EventsMetrics.descriptionMax &&
      split(members).isValid;

  EventDraft copyWith({
    String? name,
    String? description,
    int? Function()? total,
    DateTime? date,
    String? Function()? singlePayer,
    List<EventPayer>? splitPayers,
    List<String>? checked,
    Map<String, int>? fixed,
    Map<String, String>? notes,
    List<PhotoDraft>? photos,
    List<DraftGuest>? guests,
  }) => EventDraft(
    name: name ?? this.name,
    description: description ?? this.description,
    total: total == null ? this.total : total(),
    date: date ?? this.date,
    singlePayer: singlePayer == null ? this.singlePayer : singlePayer(),
    splitPayers: splitPayers ?? this.splitPayers,
    checked: checked ?? this.checked,
    fixed: fixed ?? this.fixed,
    notes: notes ?? this.notes,
    photos: photos ?? this.photos,
    guests: guests ?? this.guests,
  );

  /// Sets the photos; everybody with prices marked on them takes part.
  EventDraft withPhotos(List<PhotoDraft> photos) {
    final next = copyWith(photos: photos);
    return next.copyWith(
      checked: [
        ...checked,
        for (final uid in next.consumed.keys)
          if (!checked.contains(uid)) uid,
      ],
    );
  }

  /// Checks or unchecks [uid] (unchecking drops their fixed share; a guest
  /// is removed).
  EventDraft toggle(String uid) => isGuest(uid)
      ? removeGuest(uid)
      : isChecked(uid)
      ? copyWith(
          checked: [...checked]..remove(uid),
          fixed: {...fixed}..remove(uid),
          notes: {...notes}..remove(uid),
        )
      : copyWith(checked: [...checked, uid]);

  /// Sets the share of [uid] by hand, or back to an equal part when
  /// [share] is `null`.
  EventDraft withShare(String uid, int? share, String? note) {
    final trimmed = note?.trim() ?? '';
    return copyWith(
      fixed: share == null ? ({...fixed}..remove(uid)) : {...fixed, uid: share},
      notes: share == null || trimmed.isEmpty
          ? ({...notes}..remove(uid))
          : {...notes, uid: trimmed},
    );
  }

  /// "Partes iguales": drops every share set by hand.
  EventDraft equalShares() => copyWith(fixed: const {}, notes: const {});

  /// The event this draft describes.
  GroupEvent toEvent({
    required String id,
    required String groupId,
    required String createdBy,
    required List<String> members,
  }) => GroupEvent(
    id: id,
    groupId: groupId,
    name: name.trim(),
    description: description.trim(),
    total: total ?? 0,
    date: date,
    createdBy: createdBy,
    payers: payers,
    participants: [
      for (final p in split(members).participants)
        if (guests.where((g) => g.uid == p.uid).firstOrNull case final g?)
          p.copyWith(name: g.name, colorValue: g.colorValue)
        else
          p,
    ],
    // The photos are uploaded on save (see `EventActions`).
  );
}

/// Why the name cannot be saved.
enum NameIssue { required, tooShort, tooLong }
