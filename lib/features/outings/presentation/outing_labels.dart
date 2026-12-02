import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../balances/presentation/balances_format.dart';
import '../../profile/data/profile_providers.dart';
import '../../profile/domain/user_profile.dart';
import '../domain/group_outing.dart';
import 'outings_strings.dart';

/// First name of [uid] ("Tú" for [me]); empty while the profile loads.
String firstNameOf(WidgetRef ref, String uid, {required String me}) => uid == me
    ? OutingsStrings.you
    : PersonNames.first(ref.watch(userProfileProvider(uid)).value);

/// Who paid, for the card: "pagaste tú", "pagó Carlos" or "pagaron 2".
String payerMeta(WidgetRef ref, GroupOuting outing, {required String me}) {
  final payers = outing.payers;
  if (payers.length > 1) return OutingsStrings.paidBillMany(payers.length);
  final uid = payers.firstOrNull?.uid ?? outing.createdBy;
  if (uid == me) return OutingsStrings.youPaidBill;
  return OutingsStrings.paidBill(firstNameOf(ref, uid, me: me));
}

/// "28 nov" (with the year when it is not this one).
String outingDate(DateTime date) => BalancesDates.short(date);

/// "Santiago Ruiz"; empty while the profile loads.
String fullNameOf(UserProfile? profile) => PersonNames.full(profile);
