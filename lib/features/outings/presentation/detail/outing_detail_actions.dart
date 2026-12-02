import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/fbu_toast.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../balances/presentation/balances_strings.dart';
import '../../../balances/presentation/sheets/movement_failure_message.dart';
import '../../../balances/presentation/sheets/reject_dialog.dart';
import '../../../profile/data/profile_providers.dart';
import '../../data/outings_providers.dart';
import '../../domain/outing_progress.dart';
import '../dialogs/confirm_dialog.dart';
import '../outings_strings.dart';
import 'debt_actions.dart';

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

  late final DebtActions _debts = DebtActions(
    context: context,
    ref: ref,
    groupId: progress.outing.groupId,
    me: me,
    states: progress.states.values,
    scope: OutingsStrings.outingScope(progress.outing.name, groupName),
  );

  void _toast(String message) =>
      FbuToast.show(context, message, position: FbuToastPosition.aboveActions);

  String _first(String uid) =>
      PersonNames.first(ref.read(userProfileProvider(uid)).value);

  /// "Recordarle": shares a reminder with what the person owes the user in
  /// this outing and the user's accounts.
  Future<void> remind() => _debts.remind();

  /// "Registrar pago": someone paid the user (what they owe in this outing
  /// comes preselected).
  Future<void> registerPayment() => _debts.registerPayment();

  /// "Pagar mi parte": the user pays whoever paid the bill.
  Future<void> payMyShare() => _debts.payMyShare();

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
