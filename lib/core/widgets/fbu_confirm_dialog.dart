import 'package:material_ui/material_ui.dart';

import '../../features/balances/presentation/balances_text_styles.dart';
import '../theme/app_tokens.dart';
import 'fbu_dialog.dart';

/// A question with two buttons: [cancel] (plain) and [confirm] (red, the
/// destructive one unless [destructive] is `false`, then the primary text
/// color). Completes with `true` when the user confirms.
Future<bool> showFbuConfirmDialog(
  BuildContext context, {
  required String title,
  required String text,
  required String cancel,
  required String confirm,
  bool destructive = true,
}) async =>
    await showFbuDialog<bool>(
      context: context,
      builder: (_) => FbuConfirmDialog(
        title: title,
        text: text,
        cancel: cancel,
        confirm: confirm,
        destructive: destructive,
      ),
    ) ??
    false;

/// The popup of [showFbuConfirmDialog].
class FbuConfirmDialog extends StatelessWidget {
  const FbuConfirmDialog({
    super.key,
    required this.title,
    required this.text,
    required this.cancel,
    required this.confirm,
    this.destructive = true,
  });

  final String title;
  final String text;
  final String cancel;
  final String confirm;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = BalancesTextStyles.of(context);
    final buttonStyle = TextButton.styleFrom(
      minimumSize: const Size(0, kMinInteractiveDimension),
      textStyle: Theme.of(context).textTheme.labelLarge,
    );
    return FbuDialog(
      semanticsLabel: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(title, style: styles.sheetTitle)),
          SizedBox(height: tokens.space1),
          Text(text, style: styles.sheetSubtitle),
          SizedBox(height: tokens.space2),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: tokens.space1,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                style: buttonStyle.copyWith(
                  foregroundColor: WidgetStatePropertyAll(tokens.textPrimary),
                ),
                child: Text(cancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: buttonStyle.copyWith(
                  foregroundColor: WidgetStatePropertyAll(
                    destructive ? tokens.negative : tokens.accent,
                  ),
                ),
                child: Text(confirm),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
