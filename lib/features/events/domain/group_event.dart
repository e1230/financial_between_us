import 'package:freezed_annotation/freezed_annotation.dart';

import '../../outings/domain/group_outing.dart';

part 'group_event.freezed.dart';

/// Where an event stands. Closing settles it (see `EventClosePlan`); only
/// its author closes it and reopens it.
enum EventStatus {
  open('open'),
  closed('closed');

  const EventStatus(this.wire);

  final String wire;

  /// The status stored as [value]; anything unknown counts as [open].
  static EventStatus fromWire(Object? value) =>
      values.firstWhere((s) => s.wire == value, orElse: () => open);
}

/// One payment of the settlement of an event: [from] pays [to] [amount]
/// whole pesos, as the debt [movementId] of the ledger.
@freezed
abstract class SettlementTransfer with _$SettlementTransfer {
  const factory SettlementTransfer({
    required String from,
    required String to,

    /// Whole pesos (COP), always positive.
    required int amount,
    required String movementId,
  }) = _SettlementTransfer;
}

/// A plan with several sections (a trip, a birthday), each one filled like an
/// outing (`groups/{groupId}/events/{id}`, its sections in `sections`).
///
/// What each person spent and put, and who pays whom, is computed from the
/// sections (see `EventLedger`); only the settlement written when it was
/// closed is stored, as [settlement].
@freezed
abstract class GroupEvent with _$GroupEvent {
  const factory GroupEvent({
    required String id,
    required String groupId,

    /// "Viaje a Villa de Leyva" (2–40 characters).
    required String name,

    /// What it is about (0–140 characters).
    @Default('') String description,

    /// First day of the plan (informative: it does not limit the sections).
    required DateTime dateFrom,

    /// Last day of the plan, `null` for a single day.
    DateTime? dateTo,

    /// The members taking part (2–10), the author included.
    @Default(<String>[]) List<String> participantUids,

    /// At most 4, the first one is the cover (no prices marked on them).
    @Default(<OutingPhoto>[]) List<OutingPhoto> photos,
    @Default(EventStatus.open) EventStatus status,
    DateTime? closedAt,
    String? closedBy,

    /// How many times it was closed (0 = never): the settlement version.
    @Default(0) int settlementVersion,

    /// The settlement in force: the payments written when it was closed.
    @Default(<SettlementTransfer>[]) List<SettlementTransfer> settlement,
    required String createdBy,

    /// Set by the server; `null` while a local write is pending.
    DateTime? createdAt,
    DateTime? updatedAt,

    /// Soft delete.
    @Default(false) bool deleted,
    DateTime? deletedAt,
  }) = _GroupEvent;

  const GroupEvent._();

  bool get isOpen => status == EventStatus.open;
  bool get isClosed => status == EventStatus.closed;

  bool isParticipant(String uid) => participantUids.contains(uid);

  /// The cover photo, if there is one.
  OutingPhoto? get cover => photos.firstOrNull;

  /// It was closed before (and then reopened) or is closed now.
  bool get hasBeenClosed => settlementVersion > 0;
}

/// A part of an event, filled like an outing: a bill that one or more people
/// paid and that is split among who took part
/// (`groups/{groupId}/events/{eventId}/sections/{id}`).
@freezed
abstract class EventSection with _$EventSection {
  const factory EventSection({
    required String id,
    required String eventId,
    required String groupId,

    /// "Hospedaje" (2–40 characters).
    required String name,

    /// Whole pesos (COP), the whole bill.
    required int total,

    /// When it happened (chosen by the user).
    required DateTime date,

    /// Position in the event (0 first).
    @Default(0) int order,

    /// They add up to [total].
    @Default(<OutingPayer>[]) List<OutingPayer> payers,

    /// They add up to [total].
    @Default(<OutingParticipant>[]) List<OutingParticipant> participants,

    /// At most 4; the first one is the cover.
    @Default(<OutingPhoto>[]) List<OutingPhoto> photos,
    required String createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,

    /// Soft delete.
    @Default(false) bool deleted,
    DateTime? deletedAt,
  }) = _EventSection;

  const EventSection._();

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

  /// Payers and participants with an account, payers first.
  List<String> get memberUids => {
    for (final p in payers) p.uid,
    for (final p in participants)
      if (!p.isGuest) p.uid,
  }.toList();
}
