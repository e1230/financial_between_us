import 'package:freezed_annotation/freezed_annotation.dart';

import '../../contacts/domain/contact_party.dart';

part 'group_outing.freezed.dart';

/// Someone who paid (part of) the bill of an outing.
@freezed
abstract class OutingPayer with _$OutingPayer {
  const factory OutingPayer({
    required String uid,

    /// Whole pesos (COP), always positive.
    required int amount,
  }) = _OutingPayer;
}

/// Someone who took part in an outing and their share of the bill.
///
/// A guest is a contact of the outing's author (a person without an account,
/// `uid` = `contact:{id}`): they take part in the split, but their share
/// creates no debt (the payers cover it) and the other members cannot read
/// the author's contacts, so their [name] and [colorValue] are kept here.
@freezed
abstract class OutingParticipant with _$OutingParticipant {
  const factory OutingParticipant({
    required String uid,

    /// Whole pesos (COP).
    required int share,

    /// The share was set by hand ("Editado"); the rest is split equally.
    @Default(false) bool fixed,

    /// Parts of the bill that are theirs (at least 1); only counts without
    /// a [fixed] share.
    @Default(1) int units,

    /// Short note of a fixed share ("sin carne").
    String? note,

    /// Only for a guest: their name when the outing was saved.
    String? name,

    /// Only for a guest: the color of their avatar, opaque ARGB.
    int? colorValue,
  }) = _OutingParticipant;

  const OutingParticipant._();

  /// A person without an account (see [OutingParticipant]), also while the
  /// form has not given them their [name] yet.
  bool get isGuest => name != null || ContactParty.isContact(uid);
}

/// How the amount of a [PriceMark] was set.
enum PriceSource {
  /// Read from the photo (OCR on the device).
  read('read'),

  /// Typed by hand (the number could not be read, or it was corrected).
  typed('typed');

  const PriceSource(this.wire);

  final String wire;

  /// The source stored as [value]; anything unknown counts as [typed].
  static PriceSource fromWire(Object? value) =>
      values.firstWhere((s) => s.wire == value, orElse: () => typed);
}

/// A box drawn on a photo around the price of what [uid] consumed.
///
/// The box is stored as fractions (0 to 1) of the upright photo, so it
/// does not depend on the resolution it is shown at.
@freezed
abstract class PriceMark with _$PriceMark {
  const factory PriceMark({
    required String uid,
    required double left,
    required double top,
    required double width,
    required double height,

    /// Whole pesos (COP), always positive.
    required int amount,
    @Default(PriceSource.read) PriceSource source,
  }) = _PriceMark;
}

/// A photo of an outing (the bill or anything else), stored in Cloudinary,
/// with the prices marked on it.
@freezed
abstract class OutingPhoto with _$OutingPhoto {
  const factory OutingPhoto({
    /// Cloudinary `secure_url`.
    required String url,
    @Default(0) int width,
    @Default(0) int height,
    @Default(0) int bytes,

    /// "Factura" for the first one.
    String? label,

    /// The prices marked on it, per person.
    @Default(<PriceMark>[]) List<PriceMark> marks,
  }) = _OutingPhoto;
}

/// An outing (or any plan) with a bill that one or more people paid and
/// that is split among those who took part (`groups/{groupId}/outings/{id}`).
///
/// Creating it writes one debt (`kind: outing`) per participant and payer in
/// the ledger. Whether it is open or closed is computed from those debts
/// (see `OutingProgress`), never stored.
@freezed
abstract class GroupOuting with _$GroupOuting {
  const factory GroupOuting({
    required String id,
    required String groupId,

    /// "Asado donde Feli" (2–40 characters).
    required String name,

    /// What it was about (0–140 characters).
    @Default('') String description,

    /// Whole pesos (COP), the whole bill (the tip included).
    required int total,

    /// When it happened (chosen by the user).
    required DateTime date,
    required String createdBy,

    /// Set by the server; `null` while a local write is pending.
    DateTime? createdAt,
    DateTime? updatedAt,

    /// They add up to [total]; by default only [createdBy].
    @Default(<OutingPayer>[]) List<OutingPayer> payers,

    /// They add up to [total].
    @Default(<OutingParticipant>[]) List<OutingParticipant> participants,

    /// At most 4; the first one is the cover.
    @Default(<OutingPhoto>[]) List<OutingPhoto> photos,

    /// Soft delete.
    @Default(false) bool deleted,
    DateTime? deletedAt,
  }) = _GroupOuting;

  const GroupOuting._();

  /// Payers and participants with an account, for `array-contains`
  /// queries: payers first, without repeats. Guests are left out.
  List<String> get memberUids => {
    for (final p in payers) p.uid,
    for (final p in participants)
      if (!p.isGuest) p.uid,
  }.toList();

  /// How many people took part (guests included).
  int get peopleCount => participants.length;

  /// The participants without an account (see [OutingParticipant]).
  List<OutingParticipant> get guests => [
    for (final p in participants)
      if (p.isGuest) p,
  ];

  /// What [uid] paid of the bill (0 when they did not pay).
  int paidBy(String uid) =>
      payers.where((p) => p.uid == uid).fold(0, (sum, p) => sum + p.amount);

  /// The share of [uid], or `null` when they did not take part.
  int? shareOf(String uid) =>
      participants.where((p) => p.uid == uid).firstOrNull?.share;

  /// The parts of [uid] (1 when they did not take part).
  int unitsOf(String uid) =>
      participants.where((p) => p.uid == uid).firstOrNull?.units ?? 1;

  bool isPayer(String uid) => payers.any((p) => p.uid == uid);

  bool isParticipant(String uid) => participants.any((p) => p.uid == uid);

  /// The cover photo, if there is one.
  OutingPhoto? get cover => photos.firstOrNull;
}
