import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../balances/presentation/balances_format.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';

/// "Desde" / "Hasta (opcional)": a 72 dp `surfaceVariant` field with the
/// label and the day (or [emptyText]); with [onClear] a × empties it.
class EventDateField extends StatelessWidget {
  const EventDateField({
    super.key,
    required this.label,
    required this.date,
    required this.enabled,
    required this.onTap,
    this.emptyText = EventsStrings.noEndDate,
    this.onClear,
  });

  final String label;
  final DateTime? date;
  final String emptyText;
  final bool enabled;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context).base;
    final text = date == null ? emptyText : BalancesDates.short(date!);
    return Semantics(
      button: true,
      label: '$label, $text',
      excludeSemantics: true,
      child: Material(
        color: tokens.surfaceVariant,
        borderRadius: BorderRadius.circular(tokens.radiusInput),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: EventsMetrics.touchTarget + 24,
            ),
            padding: EdgeInsets.only(
              left: tokens.space2,
              top: tokens.space1,
              bottom: tokens.space1,
              right: onClear == null || date == null ? tokens.space2 : 0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: styles.caption,
                      ),
                      Text(
                        text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: styles.rowTitle.copyWith(
                          fontWeight: FontWeight.w400,
                          color: date == null
                              ? tokens.textDisabled
                              : tokens.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onClear != null && date != null)
                  IconButton(
                    tooltip: EventsStrings.noEndDate,
                    constraints: const BoxConstraints.tightFor(
                      width: EventsMetrics.touchTarget,
                      height: EventsMetrics.touchTarget,
                    ),
                    color: tokens.textSecondary,
                    onPressed: enabled ? onClear : null,
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
