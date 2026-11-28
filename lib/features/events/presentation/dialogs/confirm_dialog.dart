import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_dialog.dart';
import '../../../balances/presentation/balances_text_styles.dart';
import '../events_metrics.dart';
import '../events_strings.dart';

/// "¿Descartar el evento?" with "Seguir editando" and "Descartar" (red).
/// Completes with `true` to discard it.
Future<bool> showDiscardEventDialog(BuildContext context) => _confirm(
  context,
  title: EventsStrings.discardTitle,
  text: EventsStrings.discardText,
  cancel: EventsStrings.keepEditing,
  confirm: EventsStrings.discard,
);

/// "¿Eliminar el evento?" with "Cancelar" and "Eliminar" (red). Completes
/// with `true` to delete it.
Future<bool> showDeleteEventDialog(BuildContext context) => _confirm(
  context,
  title: EventsStrings.deleteTitle,
  text: EventsStrings.deleteText,
  cancel: EventsStrings.cancel,
  confirm: EventsStrings.delete,
);

/// "¿Descartar los recuadros?" when leaving the price editor with changes.
Future<bool> showDiscardMarksDialog(BuildContext context) => _confirm(
  context,
  title: EventsStrings.discardMarksTitle,
  text: EventsStrings.discardMarksText,
  cancel: EventsStrings.keepEditing,
  confirm: EventsStrings.discard,
);

/// "¿Quitar la foto?" (and its prices).
Future<bool> showRemovePhotoDialog(BuildContext context) => _confirm(
  context,
  title: EventsStrings.removePhotoTitle,
  text: EventsStrings.removePhotoText,
  cancel: EventsStrings.cancel,
  confirm: EventsStrings.remove,
);

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String text,
  required String cancel,
  required String confirm,
}) async =>
    await showFbuDialog<bool>(
      context: context,
      builder: (_) => _ConfirmDialog(
        title: title,
        text: text,
        cancel: cancel,
        confirm: confirm,
      ),
    ) ??
    false;

class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog({
    required this.title,
    required this.text,
    required this.cancel,
    required this.confirm,
  });

  final String title;
  final String text;
  final String cancel;
  final String confirm;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = BalancesTextStyles.of(context);
    final buttonStyle = TextButton.styleFrom(
      minimumSize: const Size(0, EventsMetrics.touchTarget),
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
                  foregroundColor: WidgetStatePropertyAll(tokens.negative),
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
