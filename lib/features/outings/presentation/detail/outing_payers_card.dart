import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/money_format.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../balances/presentation/widgets/balances_card.dart';
import '../../../balances/presentation/widgets/person_avatar.dart';
import '../../../balances/presentation/widgets/section_label.dart';
import '../../../profile/data/profile_providers.dart';
import '../../domain/group_outing.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';

/// "PAGARON LA CUENTA": with several payers, each one and what they put.
class OutingPayersCard extends ConsumerWidget {
  const OutingPayersCard({super.key, required this.outing, required this.me});

  final GroupOuting outing;
  final String me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final styles = OutingsTextStyles.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel(OutingsStrings.payersSection),
        BalancesCard(
          dividerInset: OutingsMetrics.personDividerInset,
          children: [
            for (final payer in outing.payers)
              MergeSemantics(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: OutingsMetrics.personRowMinHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: OutingsMetrics.personRowPaddingH,
                      vertical: OutingsMetrics.personRowPaddingV,
                    ),
                    child: Row(
                      children: [
                        PersonAvatar(
                          profile: ref
                              .watch(userProfileProvider(payer.uid))
                              .value,
                          size: OutingsMetrics.personAvatar,
                        ),
                        const SizedBox(width: OutingsMetrics.personRowGap),
                        Expanded(
                          child: Text(
                            payer.uid == me
                                ? OutingsStrings.you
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
