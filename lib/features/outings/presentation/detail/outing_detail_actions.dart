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
import '../../../balances/presentation/sheets/movement_failure_message.dart';
import '../../../balances/presentation/sheets/register_payment_sheet.dart';
import '../../../balances/presentation/sheets/reject_dialog.dart';
import '../../../payment_accounts/data/payment_accounts_providers.dart';
import '../../../payment_accounts/domain/payment_account.dart';
import '../../../payment_accounts/domain/payment_account_rules.dart';
import '../../../payment_accounts/presentation/payment_accounts_strings.dart';
import '../../../profile/data/profile_providers.dart';
import '../../data/outings_providers.dart';
import '../../domain/outing_progress.dart';
import '../dialogs/confirm_dialog.dart';
import '../outings_strings.dart';
import 'pick_person_sheet.dart';

/// What the buttons and the menu of the outing detail do, reusing the
/// sheets of Saldos with the debts of this outing preselected.
class OutingDetailActions {
  OutingDetailActions({
    required this.context,
    required this.ref,
    required this.progress,
    required this.me,
    required this.groupName,
  });

  final BuildContext context;
  final WidgetRef ref;
  final OutingProgress progress;
  final String me;
  final String groupName;

  String get _groupId => progress.outing.groupId;

  void _toast(String message) =>
      FbuToast.show(context, message, position: FbuToastPosition.aboveActions);

  String _first(String uid) =>
      PersonNames.first(ref.read(userProfileProvider(uid)).value);

  /// What each person still owes [creditor] in this outing (or what [debtor]
  /// owes each creditor).
  Map<String, int> _pending({String? creditor, String? debtor}) {
    final amounts = <String, int>{};
    for (final s in progress.states.values) {
      if (s.remaining == 0) continue;
      if (creditor != null && s.debt.creditorUid != creditor) continue;
      if (debtor != null && s.debt.debtorUid != debtor) continue;
      final key = creditor != null ? s.debt.debtorUid : s.debt.creditorUid;
      amounts[key] = (amounts[key] ?? 0) + s.remaining;
    }
    return amounts;
  }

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
        ref.read(groupMovementsProvider(_groupId)).value ??
        const <LedgerMovement>[],
  );

  /// "Recordarle": shares a reminder with what the person owes the user in
  /// this outing and the user's accounts.
  Future<void> remind() async {
    final owed = _pending(creditor: me);
    final uid = await _pick(owed, OutingsStrings.whoToRemind);
    if (uid == null) return;
    final accounts =
        ref.read(myPaymentAccountsProvider).value ?? const <PaymentAccount>[];
    final text = BalancesStrings.reminder(
      firstName: _first(uid),
      amount: owed[uid]!,
      scope: OutingsStrings.outingScope(progress.outing.name, groupName),
      accounts: [
        for (final a in accounts)
          if (a.hasReference)
            '${a.type.label} ${PaymentAccountRules.displayReference(a)}',
      ],
    );
    await ref.read(shareServiceProvider).shareText(text);
  }

  /// "Registrar pago": someone paid the user (what they owe in this outing
  /// comes preselected).
  Future<void> registerPayment() async {
    final uid = await _pick(_pending(creditor: me), OutingsStrings.whoPays);
    if (uid == null || !context.mounted) return;
    await _payment(other: uid, theyPayMe: true);
  }

  /// "Pagar mi parte": the user pays whoever paid the bill.
  Future<void> payMyShare() async {
    final uid = await _pick(_pending(debtor: me), OutingsStrings.whoPaid);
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
      initialSelectedIds: progress
          .pendingDebtIds(debtorUid: payer, creditorUid: theyPayMe ? me : other)
          .toSet(),
    );
    if (result == null || !context.mounted) return;
    unawaited(HapticFeedback.lightImpact());
    _toast(BalancesStrings.paymentRegistered(result.amount));
  }

  /// "Rechazar mi parte": the user rejects their debt of this outing.
  Future<void> rejectMyShare() async {
    final debt = progress.rejectableDebtOf(me);
    if (debt == null) return;
    final first = _first(debt.creditorUid);
    final rejected = await showRejectDialog(
      context,
      movement: debt,
      me: me,
      otherFirstName: first,
    );
    if (rejected && context.mounted) {
      _toast(BalancesStrings.debtRejected(first));
    }
  }

  /// "Eliminar": asks, then deletes the outing and its debts and goes back.
  Future<void> delete() async {
    if (!progress.canDelete) {
      _toast(OutingsStrings.cannotDelete);
      return;
    }
    if (!await showDeleteOutingDialog(context) || !context.mounted) return;
    try {
      await ref.read(outingActionsProvider).delete(progress: progress, me: me);
    } catch (error) {
      if (context.mounted) _toast(movementFailureMessage(error));
      return;
    }
    if (!context.mounted) return;
    _toast(OutingsStrings.deleted);
    Navigator.of(context).pop();
  }
}
