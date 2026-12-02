import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/platform/share_service.dart';
import '../../../../core/widgets/fbu_toast.dart';
import '../../../balances/data/balances_providers.dart';
import '../../../balances/domain/ledger_movement.dart';
import '../../../balances/domain/pair_ledger.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../balances/presentation/balances_strings.dart';
import '../../../balances/presentation/sheets/register_payment_sheet.dart';
import '../../../payment_accounts/data/payment_accounts_providers.dart';
import '../../../payment_accounts/domain/payment_account.dart';
import '../../../payment_accounts/domain/payment_account_rules.dart';
import '../../../payment_accounts/presentation/payment_accounts_strings.dart';
import '../../../profile/data/profile_providers.dart';
import '../../domain/outing_debt_state.dart';
import '../outings_strings.dart';
import 'pick_person_sheet.dart';

/// "Recordarle", "Registrar pago" and "Pagar mi parte" for a set of debts of
/// the ledger (the ones of an outing, or the settlement of an event),
/// reusing the sheets of Saldos with those debts preselected.
class DebtActions {
  DebtActions({
    required this.context,
    required this.ref,
    required this.groupId,
    required this.me,
    required this.states,
    required this.scope,
  });

  final BuildContext context;
  final WidgetRef ref;
  final String groupId;
  final String me;

  /// The debts and how they stand.
  final Iterable<OutingDebtState> states;

  /// What the reminder says the debt is about (`«Asado» (Low IQ Group)`).
  final String scope;

  void _toast(String message) =>
      FbuToast.show(context, message, position: FbuToastPosition.aboveActions);

  /// First name of [uid]; the screen keeps the profiles of everybody the
  /// debts name loaded (watched), so this only reads them.
  String _first(String uid) =>
      PersonNames.first(ref.read(userProfileProvider(uid)).value);

  /// What each person still owes [creditor] in these debts (or what
  /// [debtor] owes each creditor).
  Map<String, int> pending({String? creditor, String? debtor}) {
    final amounts = <String, int>{};
    for (final s in states) {
      if (s.remaining == 0) continue;
      if (creditor != null && s.debt.creditorUid != creditor) continue;
      if (debtor != null && s.debt.debtorUid != debtor) continue;
      final key = creditor != null ? s.debt.debtorUid : s.debt.creditorUid;
      amounts[key] = (amounts[key] ?? 0) + s.remaining;
    }
    return amounts;
  }

  /// Ids of the debts pending from [debtorUid] to [creditorUid]: what
  /// "Registrar pago" preselects.
  List<String> pendingDebtIds({String? debtorUid, String? creditorUid}) => [
    for (final s in states)
      if (s.remaining > 0 &&
          (debtorUid == null || s.debt.debtorUid == debtorUid) &&
          (creditorUid == null || s.debt.creditorUid == creditorUid))
        s.debt.id,
  ];

  /// The person of [amounts]: the only one, or the one the user picks.
  Future<String?> _pick(Map<String, int> amounts, String title) async {
    if (amounts.isEmpty) return null;
    if (amounts.length == 1) return amounts.keys.single;
    return showPickPersonSheet(context, title: title, amounts: amounts);
  }

  PairLedger _ledgerWith(String other) => PairLedger.compute(
    me: me,
    other: other,
    movements:
        ref.read(groupMovementsProvider(groupId)).value ??
        const <LedgerMovement>[],
  );

  /// "Recordarle": shares a reminder with what the person owes the user and
  /// the user's accounts.
  Future<void> remind() async {
    final owed = pending(creditor: me);
    final uid = await _pick(owed, OutingsStrings.whoToRemind);
    if (uid == null) return;
    final accounts =
        ref.read(myPaymentAccountsProvider).value ?? const <PaymentAccount>[];
    final text = BalancesStrings.reminder(
      firstName: _first(uid),
      amount: owed[uid]!,
      scope: scope,
      accounts: [
        for (final a in accounts)
          if (a.hasReference)
            '${a.type.label} ${PaymentAccountRules.displayReference(a)}',
      ],
    );
    await ref.read(shareServiceProvider).shareText(text);
  }

  /// "Registrar pago": someone paid the user (what they owe comes
  /// preselected).
  Future<void> registerPayment() async {
    final uid = await _pick(pending(creditor: me), OutingsStrings.whoPays);
    if (uid == null || !context.mounted) return;
    await _payment(other: uid, theyPayMe: true);
  }

  /// "Pagar mi parte": the user pays whoever they owe.
  Future<void> payMyShare() async {
    final uid = await _pick(pending(debtor: me), OutingsStrings.whoPaid);
    if (uid == null || !context.mounted) return;
    await _payment(other: uid, theyPayMe: false);
  }

  Future<void> _payment({
    required String other,
    required bool theyPayMe,
  }) async {
    final ledger = _ledgerWith(other);
    final payer = theyPayMe ? other : me;
    final result = await showRegisterPaymentSheet(
      context,
      me: me,
      otherUid: other,
      otherFirstName: _first(other),
      theyPayMe: theyPayMe,
      pendings: ledger.pendingsOwedBy(payer),
      initialSelectedIds: pendingDebtIds(
        debtorUid: payer,
        creditorUid: theyPayMe ? me : other,
      ).toSet(),
    );
    if (result == null || !context.mounted) return;
    unawaited(HapticFeedback.lightImpact());
    _toast(BalancesStrings.paymentRegistered(result.amount));
  }
}
