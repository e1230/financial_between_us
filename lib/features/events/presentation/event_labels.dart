import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../balances/presentation/balances_format.dart';
import '../../profile/data/profile_providers.dart';
import '../../profile/domain/user_profile.dart';
import '../domain/group_event.dart';
import 'events_strings.dart';

/// First name of [uid] ("Tú" for [me]); empty while the profile loads.
String firstNameOf(WidgetRef ref, String uid, {required String me}) => uid == me
    ? EventsStrings.you
    : PersonNames.first(ref.watch(userProfileProvider(uid)).value);

/// Who paid, for the card: "pagaste tú", "pagó Carlos" or "pagaron 2".
String payerMeta(WidgetRef ref, GroupEvent event, {required String me}) {
  final payers = event.payers;
  if (payers.length > 1) return EventsStrings.paidBillMany(payers.length);
  final uid = payers.firstOrNull?.uid ?? event.createdBy;
  if (uid == me) return EventsStrings.youPaidBill;
  return EventsStrings.paidBill(firstNameOf(ref, uid, me: me));
}

/// "28 nov" (with the year when it is not this one).
String eventDate(DateTime date) => BalancesDates.short(date);

/// "Santiago Ruiz"; empty while the profile loads.
String fullNameOf(UserProfile? profile) => PersonNames.full(profile);
