import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../balances/presentation/widgets/person_avatar.dart';
import '../../../profile/data/profile_providers.dart';
import '../../domain/group_outing.dart';
import '../outing_labels.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';

/// "¿QUIÉN PAGÓ?": a 64 dp row with the payer's avatar, "Pagaste tú todo"
/// (or "Pagó Feli", or "Pagaron 2 personas" with the amounts) and a
/// chevron. Opens the sheet to change it.
class PayersRow extends ConsumerWidget {
  const PayersRow({
    super.key,
    required this.payers,
    required this.me,
    required this.onTap,
  });

  final List<OutingPayer> payers;
  final String me;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final single = payers.length == 1 ? payers.single.uid : null;
    final String title;
    final String detail;
    if (single == null) {
      title = OutingsStrings.paidByMany(payers.length);
      detail = [
        for (final p in payers)
          OutingsStrings.payerDetail(firstNameOf(ref, p.uid, me: me), p.amount),
      ].join(' · ');
    } else {
      title = single == me
          ? OutingsStrings.youPaidAll
          : OutingsStrings.paidBy(firstNameOf(ref, single, me: me));
      detail = OutingsStrings.tapToChange;
    }

    const size = OutingsMetrics.payerAvatar;
    final shown = payers.take(OutingsMetrics.maxPendingAvatars).toList();
    final avatars = SizedBox(
      width: size + OutingsMetrics.payerStackOverlap * (shown.length - 1),
      height: size,
      child: Stack(
        children: [
          for (var i = 0; i < shown.length; i++)
            Positioned(
              left: OutingsMetrics.payerStackOverlap * i,
              child: PersonAvatar(
                profile: ref.watch(userProfileProvider(shown[i].uid)).value,
                size: size,
              ),
            ),
        ],
      ),
    );

    return Semantics(
      button: true,
      label: '$title. $detail',
      excludeSemantics: true,
      child: Material(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: OutingsMetrics.payerRowHeight,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.space2,
                vertical: tokens.space1,
              ),
              child: Row(
                children: [
                  if (shown.isNotEmpty) avatars,
                  const SizedBox(width: OutingsMetrics.personRowGap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: styles.rowTitle,
                        ),
                        Text(
                          detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: styles.rowDetail,
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: tokens.textSecondary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
