import '../../../contacts/domain/contact_party.dart';
import '../../../profile/domain/user_profile.dart';
import '../../domain/outing_splitter.dart';
import '../../domain/group_outing.dart';
import '../../domain/photo_draft.dart';
import '../../domain/photo_marks.dart';
import '../outings_metrics.dart';

/// A guest of the draft: a contact of the author (a person without an
/// account), with the name and color the outing keeps for them.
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

/// What the outing form holds while it is being filled. Immutable: every
/// change makes a new draft.
final class OutingDraft {
  const OutingDraft({
    required this.date,
    required this.singlePayer,
    this.name = '',
    this.description = '',
    this.total,
    this.splitPayers = const [],
    this.checked = const [],
    this.fixed = const {},
    this.notes = const {},
    this.units = const {},
    this.photos = const [],
    this.guests = const [],
  });

  /// A new outing of [me]: they paid everything and only they are checked.
  factory OutingDraft.newFor(String me, {required DateTime now}) =>
      OutingDraft(date: now, singlePayer: me, checked: [me]);

  /// The draft of an existing [outing], to edit it.
  factory OutingDraft.of(GroupOuting outing) => OutingDraft(
    name: outing.name,
    description: outing.description,
    total: outing.total,
    date: outing.date,
    singlePayer: outing.payers.length == 1 ? outing.payers.single.uid : null,
    splitPayers: outing.payers.length == 1 ? const [] : outing.payers,
    checked: [for (final p in outing.participants) p.uid],
    fixed: {
      for (final p in outing.participants)
        if (p.fixed) p.uid: p.share,
    },
    notes: {for (final p in outing.participants) p.uid: ?p.note},
    units: {
      for (final p in outing.participants)
        if (p.units > 1 && !p.fixed) p.uid: p.units,
    },
    photos: [for (final p in outing.photos) PhotoDraft.of(p)],
    guests: [
      for (final p in outing.guests)
        DraftGuest(
          uid: p.uid,
          name: p.name ?? '',
          colorValue: p.colorValue ?? UserProfile.defaultColorValue,
        ),
    ],
  );

  /// At most this many photos per outing.
  static const int maxPhotos = 4;

  final String name;
  final String description;

  /// Whole pesos, or `null` while empty.
  final int? total;
  final DateTime date;

  /// Who paid everything, or `null` when several people paid
  /// ([splitPayers]).
  final String? singlePayer;
  final List<OutingPayer> splitPayers;

  /// Uids of the participants (any order; [split] follows the members).
  final List<String> checked;

  /// Shares set by hand, by uid.
  final Map<String, int> fixed;

  /// Notes of the shares set by hand, by uid.
  final Map<String, String> notes;

  /// Parts of the bill of each participant without a share set by hand
  /// (only those above 1), by uid.
  final Map<String, int> units;

  /// The photos, the cover first, with the prices marked on them.
  final List<PhotoDraft> photos;

  /// People without an account who take part, in the order they were
  /// added. They are always in [checked]; removing them is [removeGuest].
  final List<DraftGuest> guests;

  /// [uid] is a guest of the draft.
  bool isGuest(String uid) => guests.any((g) => g.uid == uid);

  /// Profiles of the guests, for `OutingGuestsScope`.
  Map<String, UserProfile> get guestProfiles => {
    for (final g in guests) g.uid: g.asProfile,
  };

  /// Adds [guest] (they take part right away).
  OutingDraft addGuest(DraftGuest guest) => isGuest(guest.uid)
      ? this
      : copyWith(guests: [...guests, guest], checked: [...checked, guest.uid]);

  /// Removes the guest [uid] (and their share set by hand).
  OutingDraft removeGuest(String uid) => copyWith(
    guests: [
      for (final g in guests)
        if (g.uid != uid) g,
    ],
    checked: [...checked]..remove(uid),
    fixed: {...fixed}..remove(uid),
    notes: {...notes}..remove(uid),
    units: {...units}..remove(uid),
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
  List<OutingPayer> get payers => switch (singlePayer) {
    final uid? => [OutingPayer(uid: uid, amount: total ?? 0)],
    null => splitPayers,
  };

  bool isChecked(String uid) => checked.contains(uid);

  /// Parts of [uid] (1 by default).
  int unitsOf(String uid) => units[uid] ?? 1;

  /// Somebody checked has a share set by hand or more than one part.
  bool get hasCustomShares =>
      fixed.keys.any(checked.contains) || units.keys.any(checked.contains);

  /// The shares, with participants in the order of [members].
  OutingSplit split(List<String> members) => OutingSplitter.split(
    total: total ?? 0,
    payers: payers,
    participants: [
      for (final uid in [
        ...members.where(checked.contains),
        ...checked.where((uid) => !members.contains(uid)),
      ])
        SplitParticipant(
          uid: uid,
          fixedShare: fixed[uid],
          note: notes[uid],
          units: unitsOf(uid),
        ),
    ],
    consumed: consumed,
  );

  /// Error of the name, or `null` when it is fine (or still empty).
  NameIssue? get nameIssue {
    final length = name.trim().length;
    if (length == 0) return NameIssue.required;
    if (length < OutingsMetrics.nameMin) return NameIssue.tooShort;
    if (length > OutingsMetrics.nameMax) return NameIssue.tooLong;
    return null;
  }

  /// Ready to be saved.
  bool isValid(List<String> members) =>
      nameIssue == null &&
      description.trim().length <= OutingsMetrics.descriptionMax &&
      split(members).isValid;

  OutingDraft copyWith({
    String? name,
    String? description,
    int? Function()? total,
    DateTime? date,
    String? Function()? singlePayer,
    List<OutingPayer>? splitPayers,
    List<String>? checked,
    Map<String, int>? fixed,
    Map<String, String>? notes,
    Map<String, int>? units,
    List<PhotoDraft>? photos,
    List<DraftGuest>? guests,
  }) => OutingDraft(
    name: name ?? this.name,
    description: description ?? this.description,
    total: total == null ? this.total : total(),
    date: date ?? this.date,
    singlePayer: singlePayer == null ? this.singlePayer : singlePayer(),
    splitPayers: splitPayers ?? this.splitPayers,
    checked: checked ?? this.checked,
    fixed: fixed ?? this.fixed,
    notes: notes ?? this.notes,
    units: units ?? this.units,
    photos: photos ?? this.photos,
    guests: guests ?? this.guests,
  );

  /// Sets the photos; everybody with prices marked on them takes part.
  OutingDraft withPhotos(List<PhotoDraft> photos) {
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
  OutingDraft toggle(String uid) => isGuest(uid)
      ? removeGuest(uid)
      : isChecked(uid)
      ? copyWith(
          checked: [...checked]..remove(uid),
          fixed: {...fixed}..remove(uid),
          notes: {...notes}..remove(uid),
          units: {...units}..remove(uid),
        )
      : copyWith(checked: [...checked, uid]);

  /// Sets the share of [uid] by hand, or back to an equal part when
  /// [share] is `null`.
  OutingDraft withShare(String uid, int? share, String? note) {
    final trimmed = note?.trim() ?? '';
    return copyWith(
      fixed: share == null ? ({...fixed}..remove(uid)) : {...fixed, uid: share},
      // A share set by hand wins over the parts.
      units: share == null ? units : ({...units}..remove(uid)),
      notes: share == null || trimmed.isEmpty
          ? ({...notes}..remove(uid))
          : {...notes, uid: trimmed},
    );
  }

  /// Sets the parts of [uid], from 1 to [OutingsMetrics.unitsMax] (1 is the
  /// default and is not stored).
  OutingDraft withUnits(String uid, int value) {
    final clamped = value.clamp(1, OutingsMetrics.unitsMax);
    return copyWith(
      units: clamped == 1
          ? ({...units}..remove(uid))
          : {...units, uid: clamped},
    );
  }

  /// "Partes iguales": drops every share set by hand and every extra part.
  OutingDraft equalShares() =>
      copyWith(fixed: const {}, notes: const {}, units: const {});

  /// The outing this draft describes.
  GroupOuting toOuting({
    required String id,
    required String groupId,
    required String createdBy,
    required List<String> members,
  }) => GroupOuting(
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
    // The photos are uploaded on save (see `OutingActions`).
  );
}

/// Why the name cannot be saved.
enum NameIssue { required, tooShort, tooLong }
