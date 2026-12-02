import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/utils/accent_color.dart';
import '../domain/group_outing.dart';
import 'outing_mapper.dart' show OutingFields;

/// How the parts of a bill (payers, participants and photos) are stored,
/// shared by the documents of an outing and of a section of an event.
abstract final class BillWire {
  /// `[{uid, amount}]`.
  static List<Map<String, Object?>> payersToWire(List<OutingPayer> payers) => [
    for (final p in payers)
      {OutingFields.uid: p.uid, OutingFields.amount: p.amount},
  ];

  /// `[{uid, share, fixed, units?, note?, name?, color?}]`.
  static List<Map<String, Object?>> participantsToWire(
    List<OutingParticipant> participants,
  ) => [
    for (final p in participants)
      {
        OutingFields.uid: p.uid,
        OutingFields.share: p.share,
        OutingFields.fixed: p.fixed,
        if (p.units > 1 && !p.fixed) OutingFields.units: p.units,
        OutingFields.note: ?p.note,
        OutingFields.guestName: ?p.name,
        if (p.colorValue case final color? when p.isGuest)
          OutingFields.guestColor: AccentColor.toHex(color),
      },
  ];

  /// `[{url, width, height, bytes, label?, marks}]`.
  static List<Map<String, Object?>> photosToWire(List<OutingPhoto> photos) => [
    for (final p in photos)
      {
        OutingFields.photoUrl: p.url,
        OutingFields.photoWidth: p.width,
        OutingFields.photoHeight: p.height,
        OutingFields.photoBytes: p.bytes,
        OutingFields.photoLabel: ?p.label,
        OutingFields.photoMarks: [
          for (final m in p.marks)
            {
              OutingFields.uid: m.uid,
              OutingFields.markLeft: m.left,
              OutingFields.markTop: m.top,
              OutingFields.markWidth: m.width,
              OutingFields.markHeight: m.height,
              OutingFields.amount: m.amount,
              OutingFields.markSource: m.source.wire,
            },
        ],
      },
  ];

  static List<OutingPayer> payersFrom(Object? value) => [
    for (final item in maps(value))
      if (item[OutingFields.uid] is String && item[OutingFields.amount] is int)
        OutingPayer(
          uid: item[OutingFields.uid] as String,
          amount: item[OutingFields.amount] as int,
        ),
  ];

  static List<OutingParticipant> participantsFrom(Object? value) => [
    for (final item in maps(value))
      if (item[OutingFields.uid] is String && item[OutingFields.share] is int)
        OutingParticipant(
          uid: item[OutingFields.uid] as String,
          share: item[OutingFields.share] as int,
          fixed: item[OutingFields.fixed] == true,
          units: switch (item[OutingFields.units]) {
            final int value when value >= 1 => value,
            _ => 1,
          },
          note: item[OutingFields.note] as String?,
          name: item[OutingFields.guestName] as String?,
          colorValue: AccentColor.fromHex(
            item[OutingFields.guestColor] as String?,
          ),
        ),
  ];

  static List<OutingPhoto> photosFrom(Object? value) => [
    for (final item in maps(value))
      if (item[OutingFields.photoUrl] is String)
        OutingPhoto(
          url: item[OutingFields.photoUrl] as String,
          width: intOf(item[OutingFields.photoWidth]),
          height: intOf(item[OutingFields.photoHeight]),
          bytes: intOf(item[OutingFields.photoBytes]),
          label: item[OutingFields.photoLabel] as String?,
          marks: [
            for (final mark in maps(item[OutingFields.photoMarks]))
              ?_mark(mark),
          ],
        ),
  ];

  /// A mark, or `null` when it is not a valid one (outside the photo, no
  /// person, no positive amount).
  static PriceMark? _mark(Map<Object?, Object?> data) {
    double? fraction(String key) {
      final value = data[key];
      return value is num && value >= 0 && value <= 1 ? value.toDouble() : null;
    }

    final uid = data[OutingFields.uid];
    final amount = data[OutingFields.amount];
    final left = fraction(OutingFields.markLeft);
    final top = fraction(OutingFields.markTop);
    final width = fraction(OutingFields.markWidth);
    final height = fraction(OutingFields.markHeight);
    if (uid is! String ||
        uid.isEmpty ||
        amount is! int ||
        amount <= 0 ||
        left == null ||
        top == null ||
        width == null ||
        height == null ||
        width == 0 ||
        height == 0) {
      return null;
    }
    return PriceMark(
      uid: uid,
      left: left,
      top: top,
      width: width,
      height: height,
      amount: amount,
      source: PriceSource.fromWire(data[OutingFields.markSource]),
    );
  }

  static Iterable<Map<Object?, Object?>> maps(Object? value) =>
      value is List ? value.whereType<Map<Object?, Object?>>() : const [];

  static int intOf(Object? value) => value is int ? value : 0;

  static DateTime? dateOf(Object? value) =>
      value is Timestamp ? value.toDate() : null;
}
