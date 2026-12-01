import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_dialog.dart';
import '../../../auth/data/auth_providers.dart';
import '../../../payment_accounts/presentation/payment_accounts_metrics.dart';
import '../../../payment_accounts/presentation/payment_accounts_strings.dart';
import '../../../payment_accounts/presentation/payment_accounts_text_styles.dart';
import '../../data/contacts_providers.dart';
import '../../domain/contact.dart';
import '../../domain/contact_validators.dart';
import '../contacts_strings.dart';

/// Asks before deleting [contact] and deletes it (soft delete) on confirm.
/// With something still pending ([balance] ≠ 0) it only explains why it
/// cannot be deleted. Completes with `true` once deleted.
Future<bool> showDeleteContactDialog(
  BuildContext context, {
  required ExternalContact contact,
  required int balance,
}) async =>
    await showFbuDialog<bool>(
      context: context,
      builder: (_) => DeleteContactDialog(contact: contact, balance: balance),
    ) ??
    false;

class DeleteContactDialog extends ConsumerStatefulWidget {
  const DeleteContactDialog({
    super.key,
    required this.contact,
    required this.balance,
  });

  final ExternalContact contact;

  /// Whole pesos pending with them (positive: they owe the user).
  final int balance;

  @override
  ConsumerState<DeleteContactDialog> createState() =>
      _DeleteContactDialogState();
}

class _DeleteContactDialogState extends ConsumerState<DeleteContactDialog> {
  bool _busy = false;
  String? _error;

  bool get _canDelete => ContactValidators.canDelete(widget.balance);

  Future<void> _delete() async {
    final uid = ref.read(authStateChangesProvider).value?.uid;
    if (uid == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(contactsRepositoryProvider)
          .delete(uid: uid, contact: widget.contact);
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = ContactsStrings.failure(error);
        });
      }
      return;
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = PaymentAccountsTextStyles.of(context);
    final name = widget.contact.name;
    final title = ContactsStrings.deleteTitle(name);
    final error = _error;
    final buttonStyle = TextButton.styleFrom(
      minimumSize: const Size(0, PaymentAccountsMetrics.touchTarget),
      textStyle: Theme.of(context).textTheme.labelLarge,
    );
    return FbuDialog(
      semanticsLabel: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: styles.dialogTitle),
          ),
          SizedBox(height: tokens.space1),
          Text(
            _canDelete
                ? ContactsStrings.deleteText
                : ContactsStrings.cannotDelete(name, widget.balance),
            style: styles.dialogText,
          ),
          if (error != null) ...[
            SizedBox(height: tokens.space2),
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: styles.dialogText.copyWith(color: tokens.negative),
              ),
            ),
          ],
          SizedBox(height: tokens.space2),
          // Right-aligned; wraps instead of overflowing with large text.
          Wrap(
            alignment: WrapAlignment.end,
            spacing: tokens.space1,
            children: [
              TextButton(
                onPressed: _busy ? null : () => Navigator.of(context).pop(),
                style: buttonStyle.copyWith(
                  foregroundColor: WidgetStatePropertyAll(tokens.textPrimary),
                ),
                child: Text(
                  _canDelete
                      ? PaymentAccountsStrings.cancel
                      : ContactsStrings.understood,
                ),
              ),
              if (_canDelete)
                TextButton(
                  onPressed: _busy ? null : _delete,
                  style: buttonStyle.copyWith(
                    foregroundColor: WidgetStatePropertyAll(
                      _busy ? tokens.textDisabled : tokens.negative,
                    ),
                  ),
                  child: const Text(ContactsStrings.delete),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
