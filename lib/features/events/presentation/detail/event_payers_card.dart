import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/money_format.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../balances/presentation/widgets/balances_card.dart';
import '../../../balances/presentation/widgets/person_avatar.dart';
import '../../../balances/presentation/widgets/section_label.dart';
import '../../../profile/data/profile_providers.dart';
import '../../domain/group_event.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';

/// "PAGARON LA CUENTA": with several payers, each one and what they put.
class EventPayersCard extends ConsumerWidget {
  const EventPayersCard({super.key, required this.event, required this.me});

  final GroupEvent event;
  final String me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final styles = EventsTextStyles.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel(EventsStrings.payersSection),
        BalancesCard(
          dividerInset: EventsMetrics.personDividerInset,
          children: [
            for (final payer in event.payers)
              MergeSemantics(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: EventsMetrics.personRowMinHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: EventsMetrics.personRowPaddingH,
                      vertical: EventsMetrics.personRowPaddingV,
                    ),
                    child: Row(
                      children: [
                        PersonAvatar(
                          profile: ref
                              .watch(userProfileProvider(payer.uid))
                              .value,
                          size: EventsMetrics.personAvatar,
                        ),
                        const SizedBox(width: EventsMetrics.personRowGap),
                        Expanded(
                          child: Text(
                            payer.uid == me
                                ? EventsStrings.you
                                : PersonNames.full(
                                    ref
                                        .watch(userProfileProvider(payer.uid))
                                        .value,
                                  ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: styles.rowTitle,
                          ),
                        ),
                        Text(
                          MoneyFormat.format(payer.amount),
                          maxLines: 1,
                          softWrap: false,
                          style: styles.rowAmount,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
