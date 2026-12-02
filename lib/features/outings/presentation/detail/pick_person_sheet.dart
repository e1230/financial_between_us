import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/money_format.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../balances/presentation/sheets/balances_sheet.dart';
import '../../../balances/presentation/widgets/balances_card.dart';
import '../../../balances/presentation/widgets/person_avatar.dart';
import '../../../profile/data/profile_providers.dart';
import '../outings_metrics.dart';
import '../outings_text_styles.dart';

/// Lets the user pick one of [amounts] (uid → whole pesos), with [title].
/// `null` when dismissed.
Future<String?> showPickPersonSheet(
  BuildContext context, {
  required String title,
  required Map<String, int> amounts,
}) => showBalancesSheet<String>(
  context: context,
  builder: (_) => BalancesSheetFrame(
    title: title,
    children: [
      BalancesCard(
        children: [
          for (final MapEntry(key: uid, value: amount) in amounts.entries)
            _PersonOption(uid: uid, amount: amount),
        ],
      ),
    ],
  ),
);

class _PersonOption extends ConsumerWidget {
  const _PersonOption({required this.uid, required this.amount});

  final String uid;
  final int amount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final styles = OutingsTextStyles.of(context);
    final profile = ref.watch(userProfileProvider(uid)).value;
    return MergeSemantics(
      child: InkWell(
        onTap: () => Navigator.of(context).pop(uid),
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
                  profile: profile,
                  size: OutingsMetrics.personAvatar,
                ),
                const SizedBox(width: OutingsMetrics.personRowGap),
                Expanded(
                  child: Text(
                    PersonNames.full(profile),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: styles.rowTitle,
                  ),
                ),
                Text(
                  MoneyFormat.format(amount),
                  maxLines: 1,
                  softWrap: false,
                  style: styles.rowAmount,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
