import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/fbu_confirm_dialog.dart';
import '../../../../core/widgets/fbu_toast.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../balances/presentation/sheets/movement_failure_message.dart';
import '../../../balances/presentation/sheets/register_debt_sheet.dart';
import '../../../contacts/data/contacts_providers.dart';
import '../../../contacts/domain/contact_party.dart';
import '../../../outings/domain/group_outing.dart';
import '../../../outings/presentation/detail/debt_actions.dart';
import '../../data/events_providers.dart';
import '../../domain/event_progress.dart';
import '../../domain/group_event.dart';
import '../events_strings.dart';

/// What the buttons and the menu of the event detail do: close, reopen and
/// delete the event, delete a section, and "Recordarle" / "Registrar pago" /
/// "Pagar mi parte" over the payments of its settlement (reusing the sheets
/// of Saldos with those debts preselected).
class EventDetailActions {
  EventDetailActions({
    required this.context,
    required this.ref,
    required this.progress,
    required this.groupName,
  });

  final BuildContext context;
  final WidgetRef ref;
  final EventProgress progress;
  final String groupName;

  String get _me => progress.me;

  late final DebtActions _debts = DebtActions(
    context: context,
    ref: ref,
    groupId: progress.event.groupId,
    me: _me,
    states: progress.states.values,
    scope: EventsStrings.eventScope(progress.event.name, groupName),
  );

  void _toast(String message) =>
      FbuToast.show(context, message, position: FbuToastPosition.aboveActions);

  /// What each person still owes the user in the settlement.
  Map<String, int> get owedToMe => _debts.pending(creditor: _me);

  /// What the user still owes in the settlement.
  Map<String, int> get iOwe => _debts.pending(debtor: _me);

  Future<void> remind() => _debts.remind();
  Future<void> registerPayment() => _debts.registerPayment();
  Future<void> payMyShare() => _debts.payMyShare();

  /// "Cerrar evento": asks, then writes the payments of the settlement in
  /// Saldos and locks the event.
  Future<void> close() async {
    final count = progress.plan.transferCount;
    final ok = await showFbuConfirmDialog(
      context,
      title: EventsStrings.closeTitle(progress.event.name),
      text: EventsStrings.closeText(count),
      cancel: EventsStrings.cancel,
      confirm: EventsStrings.closeConfirm,
      destructive: false,
    );
    if (!ok || !context.mounted) return;
    try {
      final written = await ref
          .read(eventActionsProvider)
          .close(progress: progress, me: _me);
      if (context.mounted) _toast(EventsStrings.closedToast(written));
    } catch (error) {
      if (context.mounted) _toast(movementFailureMessage(error));
    }
  }

  /// "Reabrir evento": asks, then the event accepts sections again.
  Future<void> reopen() async {
    final ok = await showFbuConfirmDialog(
      context,
      title: EventsStrings.reopenTitle,
      text: EventsStrings.reopenText,
      cancel: EventsStrings.cancel,
      confirm: EventsStrings.reopenConfirm,
      destructive: false,
    );
    if (!ok || !context.mounted) return;
    try {
      await ref.read(eventActionsProvider).reopen(progress: progress, me: _me);
      if (context.mounted) _toast(EventsStrings.reopened);
    } catch (error) {
      if (context.mounted) _toast(movementFailureMessage(error));
    }
  }

  /// "Eliminar": asks, then deletes the event and its payments and goes back.
  Future<void> delete() async {
    if (!progress.canDelete) {
      _toast(EventsStrings.cannotDelete);
      return;
    }
    final ok = await showFbuConfirmDialog(
      context,
      title: EventsStrings.deleteTitle,
      text: EventsStrings.deleteText,
      cancel: EventsStrings.cancel,
      confirm: EventsStrings.delete,
    );
    if (!ok || !context.mounted) return;
    try {
      await ref.read(eventActionsProvider).delete(progress: progress, me: _me);
    } catch (error) {
      if (context.mounted) _toast(movementFailureMessage(error));
      return;
    }
    if (!context.mounted) return;
    _toast(EventsStrings.deleted);
    Navigator.of(context).pop();
  }

  /// "Eliminar sección": asks, then deletes it.
  Future<void> deleteSection(EventSection section) async {
    final ok = await showFbuConfirmDialog(
      context,
      title: EventsStrings.deleteSectionTitle,
      text: EventsStrings.deleteSectionText,
      cancel: EventsStrings.cancel,
      confirm: EventsStrings.delete,
    );
    if (!ok || !context.mounted) return;
    try {
      await ref
          .read(eventActionsProvider)
          .deleteSection(progress: progress, section: section, me: _me);
      if (context.mounted) _toast(EventsStrings.sectionDeleted);
    } catch (error) {
      if (context.mounted) _toast(movementFailureMessage(error));
    }
  }

  void editSection(EventSection section) => context.push(
    AppRoutes.editSectionFor(
      progress.event.groupId,
      progress.event.id,
      section.id,
    ),
  );

  /// "Registrar su deuda": who added the section records what a guest owes
  /// them in their private ledger (their share, with the section as the
  /// concept). Only while the guest is still one of their contacts.
  Future<void> registerGuestDebt(
    EventSection section,
    OutingParticipant guest,
  ) async {
    final contactId = ContactParty.contactIdOf(guest.uid);
    if (contactId == null) return;
    final contact = await ref.read(contactByIdProvider(contactId).future);
    if (!context.mounted) return;
    if (contact == null || contact.isDeleted) {
      _toast(EventsStrings.guestNotInContacts);
      return;
    }
    final concept = '${progress.event.name} · ${section.name}';
    final id = await showRegisterDebtSheet(
      context,
      me: _me,
      otherUid: guest.uid,
      otherFullName: contact.name,
      otherFirstName: PersonNames.first(contact.asProfile),
      groups: contactDebtGroups,
      initialAmount: guest.share,
      // The concept holds 60 characters at most.
      initialConcept: concept.length > 60
          ? concept.substring(0, 60).trim()
          : concept,
    );
    if (id == null || !context.mounted) return;
    _toast(EventsStrings.guestDebtRegistered(contact.name));
  }
}
