import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_primary_button.dart';
import '../../../balances/presentation/sheets/amount_field.dart';
import '../../../balances/presentation/sheets/balances_sheet.dart';
import '../../../balances/presentation/sheets/direction_toggle.dart';
import '../../domain/group_outing.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';
import 'payer_rows.dart';
import 'payer_sum_status.dart';

/// Who paid, as chosen in [showWhoPaidSheet]: one person ([single]) or
/// several ([split], adding up to the total).
typedef PayerChoice = ({String? single, List<OutingPayer> split});

/// "¿Quién pagó?": one person (radios) or several (with what each one
/// put, which must add up to [total]). `null` when dismissed.
Future<PayerChoice?> showWhoPaidSheet(
  BuildContext context, {
  required int total,
  required List<String> members,
  required String me,
  required String? single,
  required List<OutingPayer> split,
}) => showBalancesSheet<PayerChoice>(
  context: context,
  builder: (_) => _WhoPaidSheet(
    total: total,
    members: members,
    me: me,
    single: single,
    split: split,
  ),
);

class _WhoPaidSheet extends ConsumerStatefulWidget {
  const _WhoPaidSheet({
    required this.total,
    required this.members,
    required this.me,
    required this.single,
    required this.split,
  });

  final int total;
  final List<String> members;
  final String me;
  final String? single;
  final List<OutingPayer> split;

  @override
  ConsumerState<_WhoPaidSheet> createState() => _WhoPaidSheetState();
}

class _WhoPaidSheetState extends ConsumerState<_WhoPaidSheet> {
  late bool _several = widget.single == null;
  late String _single = widget.single ?? widget.me;
  late final Map<String, int?> _amounts = {
    if (widget.split.isNotEmpty)
      for (final p in widget.split) p.uid: p.amount
    else
      widget.single ?? widget.me: widget.total,
  };
  late final Map<String, TextEditingController> _controllers = {
    for (final uid in widget.members)
      uid: TextEditingController(
        text: PesosInputFormatter.format(_amounts[uid]),
      ),
  };
  late final Map<String, FocusNode> _focus = {
    for (final uid in widget.members) uid: FocusNode(),
  };

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    for (final f in _focus.values) {
      f.dispose();
    }
    super.dispose();
  }

  int get _sum => _amounts.values.fold(0, (sum, v) => sum + (v ?? 0));

  bool get _valid =>
      !_several ||
      (_sum == widget.total && _amounts.values.any((v) => (v ?? 0) > 0));

  void _toggle(String uid) {
    setState(() {
      if (_amounts.containsKey(uid)) {
        _amounts.remove(uid);
        _controllers[uid]?.clear();
      } else {
        final missing = widget.total - _sum;
        final value = missing > 0 ? missing : null;
        _amounts[uid] = value;
        _controllers[uid]?.text = PesosInputFormatter.format(value);
        _focus[uid]?.requestFocus();
      }
    });
  }

  void _done() {
    if (!_several) {
      Navigator.of(context)
          .pop<PayerChoice>((single: _single, split: const []));
      return;
    }
    final split = [
      for (final uid in widget.members)
        if ((_amounts[uid] ?? 0) > 0)
          OutingPayer(uid: uid, amount: _amounts[uid]!),
    ];
    // One person with everything is the single choice.
    Navigator.of(context).pop<PayerChoice>(
      split.length == 1
          ? (single: split.single.uid, split: const [])
          : (single: null, split: split),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);

    final Widget list;
    if (_several) {
      list = Container(
        padding: EdgeInsets.symmetric(vertical: tokens.space1),
        decoration: BoxDecoration(
          color: tokens.surfaceVariant,
          borderRadius: BorderRadius.circular(tokens.radiusCard),
        ),
        child: Column(
          children: [
            for (final uid in widget.members)
              PayerAmountRow(
                uid: uid,
                me: widget.me,
                checked: _amounts.containsKey(uid),
                controller: _controllers[uid]!,
                focusNode: _focus[uid]!,
                onToggle: () => _toggle(uid),
                onChanged: (v) => setState(() => _amounts[uid] = v),
              ),
          ],
        ),
      );
    } else {
      list = Column(
        children: [
          for (final uid in widget.members)
            PayerRadioRow(
              uid: uid,
              me: widget.me,
              selected: uid == _single,
              onTap: () => setState(() => _single = uid),
            ),
        ],
      );
    }

    return BalancesSheetFrame(
      title: OutingsStrings.whoPaid,
      subtitle: OutingsStrings.totalOfBill(widget.total),
      footer: FbuPrimaryButton(
        onPressed: _valid ? _done : null,
        child: const Text(OutingsStrings.done),
      ),
      children: [
        DirectionToggle(
          theyOweMeLabel: OutingsStrings.onePerson,
          otherLabel: OutingsStrings.severalPeople,
          theyOweMe: !_several,
          onChanged: (one) => setState(() => _several = !one),
        ),
        SizedBox(height: tokens.space2),
        list,
        if (_several) ...[
          SizedBox(height: tokens.space2),
          PayerSumStatus(sum: _sum, total: widget.total),
        ],
        SizedBox(height: tokens.space2),
        Text(OutingsStrings.payersNote, style: styles.summary),
      ],
    );
  }
}
