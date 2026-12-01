import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money_format.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../balances/presentation/widgets/person_avatar.dart';
import '../../domain/group_event.dart';
import '../event_guests.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';

/// A guest of the detail (a person without an account): their name,
/// "Persona externa · su parte no genera deudas" and their share. Only the
/// author can tap it ([onTap]), to register the debt in their private
/// ledger.
class EventGuestTile extends ConsumerWidget {
  const EventGuestTile({super.key, required this.guest, this.onTap});

  final EventParticipant guest;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context);
    final profile = eventPersonOf(context, ref, guest.uid);
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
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
                  profile: profile,
                  size: EventsMetrics.personAvatar,
                ),
                const SizedBox(width: EventsMetrics.personRowGap),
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
                          EventsStrings.guest,
                          if (guest.units > 1)
                            EventsStrings.unitsCount(guest.units),
                          EventsStrings.guestShareNote,
                        ].join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: styles.rowDetail,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: EventsMetrics.personRowGap),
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
                    Text(EventsStrings.share, style: styles.meta),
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
