import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_primary_button.dart';
import '../../../balances/presentation/sheets/amount_field.dart';
import '../../../balances/presentation/sheets/balances_sheet.dart';
import '../../../balances/presentation/widgets/pill_choice.dart';
import '../../../balances/presentation/widgets/section_label.dart';
import '../outing_guests.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';

/// What [showMarkSheet] returns: the box with its price and person, or
/// [delete].
typedef MarkEdit = ({String uid, int? amount, bool delete});

/// "Precio de Juliana": the price of a box (typed when it could not be
/// read, or to correct it), whose it is and "Eliminar recuadro". `null`
/// when dismissed.
Future<MarkEdit?> showMarkSheet(
  BuildContext context, {
  required String title,
  required String uid,
  required int? amount,
  required List<String> members,
  required String me,
  String? notice,
}) => showBalancesSheet<MarkEdit>(
  context: context,
  builder: (_) => OutingGuestsScope.carry(
    context,
    _MarkSheet(
      title: title,
      uid: uid,
      amount: amount,
      members: members,
      me: me,
      notice: notice,
    ),
  ),
);

class _MarkSheet extends ConsumerStatefulWidget {
  const _MarkSheet({
    required this.title,
    required this.uid,
    required this.amount,
    required this.members,
    required this.me,
    required this.notice,
  });

  final String title;
  final String uid;
  final int? amount;
  final List<String> members;
  final String me;
  final String? notice;

  @override
  ConsumerState<_MarkSheet> createState() => _MarkSheetState();
}

class _MarkSheetState extends ConsumerState<_MarkSheet> {
  late final TextEditingController _amount = TextEditingController(
    text: PesosInputFormatter.format(widget.amount),
  );
  final FocusNode _focus = FocusNode();
  late int? _value = widget.amount;
  late String _uid = widget.uid;

  @override
  void initState() {
    super.initState();
    if (widget.amount == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final value = _value;
    final notice = widget.notice;
    return BalancesSheetFrame(
      title: widget.title,
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FbuPrimaryButton(
            onPressed: value == null || value <= 0
                ? null
                : () => Navigator.of(context)
                      .pop<MarkEdit>((uid: _uid, amount: value, delete: false)),
            child: const Text(OutingsStrings.save),
          ),
          SizedBox(
            height: OutingsMetrics.touchTarget,
            child: TextButton(
              onPressed: () =>
                  Navigator.of(context)
                      .pop<MarkEdit>((uid: _uid, amount: null, delete: true)),
              style: TextButton.styleFrom(foregroundColor: tokens.negative),
              child: const Text(OutingsStrings.deleteMark),
            ),
          ),
        ],
      ),
      children: [
        if (notice != null) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              notice,
              style: styles.summary.copyWith(color: tokens.warning),
            ),
          ),
          SizedBox(height: tokens.space2),
        ],
        AmountField(
          controller: _amount,
          focusNode: _focus,
          onChanged: (v) => setState(() => _value = v),
        ),
        SizedBox(height: tokens.space3),
        const SectionLabel(OutingsStrings.person),
        Wrap(
          spacing: tokens.space1,
          children: [
            for (final uid in widget.members)
              PillChoice(
                label: outingFirstNameOf(context, ref, uid, me: widget.me),
                selected: uid == _uid,
                onTap: () => setState(() => _uid = uid),
              ),
          ],
        ),
      ],
    );
  }
}
