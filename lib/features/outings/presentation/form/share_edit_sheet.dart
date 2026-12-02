import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_primary_button.dart';
import '../../../../core/widgets/fbu_secondary_button.dart';
import '../../../auth/presentation/widgets/fbu_text_field.dart';
import '../../../balances/presentation/sheets/amount_field.dart';
import '../../../balances/presentation/sheets/balances_sheet.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';

/// What [showShareEditSheet] returns: a share set by hand (and its note),
/// or `share == null` to go back to an equal part.
typedef ShareEdit = ({int? share, String? note});

/// "Parte de Juliana": the share of one participant and a short note
/// ("sin carne"), with "Guardar" and, when it was set by hand, "Volver a
/// partes iguales". `null` when dismissed.
Future<ShareEdit?> showShareEditSheet(
  BuildContext context, {
  required String title,
  required int share,
  required bool fixed,
  required String? note,
}) => showBalancesSheet<ShareEdit>(
  context: context,
  builder: (_) =>
      _ShareEditSheet(title: title, share: share, fixed: fixed, note: note),
);

class _ShareEditSheet extends StatefulWidget {
  const _ShareEditSheet({
    required this.title,
    required this.share,
    required this.fixed,
    required this.note,
  });

  final String title;
  final int share;
  final bool fixed;
  final String? note;

  @override
  State<_ShareEditSheet> createState() => _ShareEditSheetState();
}

class _ShareEditSheetState extends State<_ShareEditSheet> {
  late final TextEditingController _amount = TextEditingController(
    text: PesosInputFormatter.format(widget.share),
  );
  late final TextEditingController _note = TextEditingController(
    text: widget.note ?? '',
  );
  final FocusNode _amountFocus = FocusNode();
  final FocusNode _noteFocus = FocusNode();
  late int? _value = widget.share;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _amountFocus.requestFocus();
      _amount.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _amount.text.length,
      );
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    _amountFocus.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final value = _value;
    return BalancesSheetFrame(
      title: widget.title,
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FbuPrimaryButton(
            onPressed: value == null
                ? null
                : () =>
                      Navigator.of(context)
                          .pop<ShareEdit>((share: value, note: _note.text)),
            child: const Text(OutingsStrings.save),
          ),
          if (widget.fixed) ...[
            SizedBox(height: tokens.space1),
            FbuSecondaryButton(
              onPressed: () =>
                  Navigator.of(context)
                      .pop<ShareEdit>((share: null, note: null)),
              child: const Text(OutingsStrings.backToEqual),
            ),
          ],
        ],
      ),
      children: [
        AmountField(
          controller: _amount,
          focusNode: _amountFocus,
          onChanged: (v) => setState(() => _value = v),
        ),
        SizedBox(height: tokens.space2),
        FbuTextField(
          controller: _note,
          focusNode: _noteFocus,
          label: OutingsStrings.note,
          hint: OutingsStrings.noteHint,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            LengthLimitingTextInputFormatter(OutingsMetrics.noteMax),
          ],
        ),
      ],
    );
  }
}
