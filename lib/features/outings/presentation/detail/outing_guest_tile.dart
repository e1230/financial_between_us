import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money_format.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../balances/presentation/widgets/person_avatar.dart';
import '../../domain/group_outing.dart';
import '../outing_guests.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';

/// A guest of the detail (a person without an account): their name,
/// "Persona externa · su parte no genera deudas" and their share. Only the
/// author can tap it ([onTap]), to register the debt in their private
/// ledger.
class OutingGuestTile extends ConsumerWidget {
  const OutingGuestTile({super.key, required this.guest, this.onTap});

  final OutingParticipant guest;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final profile = outingPersonOf(context, ref, guest.uid);
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        PersonNames.full(profile),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: styles.rowTitle,
                      ),
                      Text(
                        [
                          OutingsStrings.guest,
                          if (guest.units > 1)
                            OutingsStrings.unitsCount(guest.units),
                          OutingsStrings.guestShareNote,
                        ].join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: styles.rowDetail,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: OutingsMetrics.personRowGap),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      MoneyFormat.format(guest.share),
                      maxLines: 1,
                      softWrap: false,
                      style: styles.rowAmount.copyWith(
                        color: tokens.textSecondary,
                      ),
                    ),
                    Text(OutingsStrings.share, style: styles.meta),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
