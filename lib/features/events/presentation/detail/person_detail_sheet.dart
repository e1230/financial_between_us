import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/widgets/fbu_primary_button.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../balances/presentation/sheets/balances_sheet.dart';
import '../../../balances/presentation/widgets/section_label.dart';
import '../../../outings/presentation/outing_guests.dart';
import '../../domain/event_progress.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';

/// What one person consumed and put in each section of the event: their
/// name, "Gastó $ X · puso $ Y" and a row per section they took part in or
/// paid.
Future<void> showPersonSheet(
  BuildContext context, {
  required EventProgress progress,
  required String uid,
}) => showBalancesSheet<void>(
  context: context,
  builder: (_) => OutingGuestsScope.carry(
    context,
    _PersonSheet(progress: progress, uid: uid),
  ),
);

class _PersonSheet extends ConsumerWidget {
  const _PersonSheet({required this.progress, required this.uid});

  final EventProgress progress;
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context).base;
    final ledger = progress.ledger;
    final profile = outingPersonOf(context, ref, uid);
    final name = uid == progress.me
        ? EventsStrings.you
        : PersonNames.full(profile);
    final rows = [
      for (final section in progress.sections)
        if (section.isParticipant(uid) || section.isPayer(uid))
          (section, section.shareOf(uid) ?? 0, section.paidBy(uid)),
    ];
    return BalancesSheetFrame(
      title: EventsStrings.personSheetTitle(name),
      subtitle: EventsStrings.spentPut(ledger.spentBy(uid), ledger.paidBy(uid)),
      footer: FbuPrimaryButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text(EventsStrings.done),
      ),
      children: [
        const SectionLabel(EventsStrings.bySection),
        DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.background,
            borderRadius: BorderRadius.circular(tokens.radiusCard),
          ),
          child: Column(
            children: [
              for (final (i, (section, share, put)) in rows.indexed) ...[
                if (i > 0)
                  Divider(height: 1, thickness: 1, color: tokens.border),
                Padding(
                  padding: EdgeInsets.all(tokens.space2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          section.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: styles.rowTitle,
                        ),
                      ),
                      SizedBox(width: tokens.space1),
                      Flexible(
                        child: Text(
                          EventsStrings.sectionLine(share, put),
                          maxLines: 2,
                          textAlign: TextAlign.end,
                          style: styles.rowDetail,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (rows.isEmpty)
                Padding(
                  padding: EdgeInsets.all(tokens.space2),
                  child: Text(MoneyFormat.format(0), style: styles.rowDetail),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
