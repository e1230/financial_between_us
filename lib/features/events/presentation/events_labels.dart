import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../balances/presentation/balances_format.dart';
import '../../profile/data/profile_providers.dart';
import '../domain/group_event.dart';
import 'events_strings.dart';

/// "28 – 30 nov", "28 nov – 2 dic" or "22 nov" (with the year when it is
/// not this one).
String eventDates(GroupEvent event, {DateTime? now}) =>
    eventDateRange(event.dateFrom, event.dateTo, now: now);

/// See [eventDates].
String eventDateRange(DateTime from, DateTime? to, {DateTime? now}) {
  final end = to;
  final sameDay =
      end == null ||
      (end.year == from.year && end.month == from.month && end.day == from.day);
  if (sameDay) return BalancesDates.short(from, now: now);
  final fromText = BalancesDates.short(from, now: now);
  final toText = BalancesDates.short(end, now: now);
  if (end.year == from.year && end.month == from.month) {
    // "28 – 30 nov": the month once.
    final dayOnly = fromText.split(' ').first;
    return EventsStrings.dates(dayOnly, toText);
  }
  return EventsStrings.dates(fromText, toText);
}

/// First name of [uid] ("Tú" for [me]); empty while the profile loads.
String eventFirstName(WidgetRef ref, String uid, {required String me}) =>
    uid == me
    ? EventsStrings.you
    : PersonNames.first(ref.watch(userProfileProvider(uid)).value);
