import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money_format.dart';
import '../../../balances/presentation/sheets/amount_field.dart';
import '../outing_labels.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';

/// "Total de la cuenta" (Inter 24/30 w600, a number keyboard and `$
/// 180.000` while typing) and "Fecha" side by side (1.4 : 1), both 72 dp.
class TotalDateRow extends StatelessWidget {
  const TotalDateRow({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.date,
    required this.enabled,
    required this.onTotal,
    required this.onPickDate,
    this.totalLabel = OutingsStrings.total,
  });

  /// "Total de la cuenta" (or "Total de la sección").
  final String totalLabel;

  final TextEditingController controller;
  final FocusNode focusNode;
  final DateTime date;
  final bool enabled;
  final ValueChanged<int?> onTotal;
  final VoidCallback onPickDate;

  /// "Hoy, 28 nov", "Ayer, 27 nov" or "25 nov".
  static String dateText(DateTime date, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final day = DateTime(date.year, date.month, date.day);
    final days = DateTime(
      today.year,
      today.month,
      today.day,
    ).difference(day).inDays;
    final short = outingDate(date);
    if (days == 0) return OutingsStrings.today(short);
    if (days == 1) return OutingsStrings.yesterday(short);
    return short;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final text = dateText(date);

    final total = ListenableBuilder(
      listenable: focusNode,
      builder: (context, _) {
        final focused = focusNode.hasFocus;
        return GestureDetector(
          onTap: enabled ? focusNode.requestFocus : null,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: OutingsMetrics.totalFieldHeight,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: tokens.space2,
              vertical: tokens.space1,
            ),
            decoration: BoxDecoration(
              color: tokens.surfaceVariant,
              borderRadius: BorderRadius.circular(tokens.radiusInput),
              border: Border.all(
                color: focused ? tokens.accent : Colors.transparent,
                width: OutingsMetrics.focusBorder,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  totalLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: styles.caption.copyWith(
                    color: focused ? tokens.accent : tokens.textSecondary,
                  ),
                ),
                TextField(
                  controller: controller,
                  focusNode: focusNode,
                  enabled: enabled,
                  keyboardType: TextInputType.number,
                  inputFormatters: const [PesosInputFormatter()],
                  style: styles.total,
                  cursorColor: tokens.accent,
                  onChanged: (v) => onTotal(PesosInputFormatter.parse(v)),
                  decoration: InputDecoration.collapsed(
                    hintText: MoneyFormat.format(0),
                    hintStyle: styles.total.copyWith(
                      color: tokens.textDisabled,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    final dateField = Semantics(
      button: true,
      label: '${OutingsStrings.date}, $text',
      excludeSemantics: true,
      child: Material(
        color: tokens.surfaceVariant,
        borderRadius: BorderRadius.circular(tokens.radiusInput),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onPickDate : null,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: OutingsMetrics.totalFieldHeight,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: tokens.space2,
              vertical: tokens.space1,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(OutingsStrings.date, style: styles.caption),
                Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: styles.rowTitle.copyWith(fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: OutingsMetrics.totalFlex, child: total),
          const SizedBox(width: OutingsMetrics.fieldGap),
          Expanded(flex: OutingsMetrics.dateFlex, child: dateField),
        ],
      ),
    );
  }
}
