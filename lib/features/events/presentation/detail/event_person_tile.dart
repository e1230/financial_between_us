import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money_format.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../balances/presentation/widgets/person_avatar.dart';
import '../../../payment_accounts/presentation/payment_accounts_strings.dart';
import '../../../profile/data/profile_providers.dart';
import '../../domain/event_progress.dart';
import '../event_labels.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';
import '../widgets/event_status_chip.dart';

/// A person of the detail. Pending: what they still owe and to whom ("te
/// debe" in green, "le debes" in red, "pendiente"), or "Rechazó su parte".
/// Paid: their share, dimmed, with a green check and "pagó".
class EventPersonTile extends ConsumerWidget {
  const EventPersonTile({
    super.key,
    required this.row,
    required this.me,
    required this.onTap,
  });

  final EventPersonRow row;
  final String me;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context);
    final profile = ref.watch(userProfileProvider(row.uid)).value;
    final isMe = row.uid == me;
    final name = isMe ? EventsStrings.you : PersonNames.full(profile);
    final nickname = PersonNames.nickname(profile);
    final handle = isMe
        ? EventsStrings.yourShare
        : nickname.isEmpty
        ? null
        : EventsStrings.handle(nickname);
    final settled = row.remaining == 0 && !row.rejected;

    String creditorName(String uid) => firstNameOf(ref, uid, me: me);
    final String detail;
    if (settled) {
      final payment = row.lastPayment;
      detail = [
        ?handle,
        if (row.units > 1) EventsStrings.unitsCount(row.units),
        if (payment != null) eventDate(payment.date),
        if (payment?.account case final account?) account.type.label,
        if (payment == null && row.offset) EventsStrings.offset,
        if (payment == null && !row.offset && row.paidTheBill)
          EventsStrings.paidTheBill,
      ].join(' · ');
    } else if (row.owesTo.length > 1) {
      detail = EventsStrings.owesBreakdown([
        for (final MapEntry(key: uid, value: amount) in row.owesTo.entries)
          uid == me
              ? EventsStrings.toYou(amount)
              : EventsStrings.toThem(amount, creditorName(uid)),
      ]);
    } else if (isMe && row.owesTo.length == 1) {
      detail = EventsStrings.yourShareOwing(
        creditorName(row.owesTo.keys.single),
      );
    } else {
      detail = [
        ?handle,
        if (row.share case final share? when !isMe)
          EventsStrings.theirShare(share),
        if (row.units > 1) EventsStrings.unitsCount(row.units),
      ].join(' · ');
    }

    final Widget trailing;
    if (settled) {
      trailing = Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            MoneyFormat.format(row.share ?? 0),
            maxLines: 1,
            softWrap: false,
            style: styles.rowAmount.copyWith(color: tokens.textSecondary),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check,
                size: EventsMetrics.checkIcon,
                color: tokens.positive,
              ),
              const SizedBox(width: EventsMetrics.chipPaddingV),
              Text(
                EventsStrings.paid,
                style: styles.meta.copyWith(color: tokens.positive),
              ),
            ],
          ),
        ],
      );
    } else if (row.rejected) {
      trailing = const RejectedChip();
    } else {
      final owesMe = row.owesTo.keys.every((c) => c == me);
      final (Color color, String label) = isMe
          ? (tokens.negative, EventsStrings.youOweThem)
          : owesMe
          ? (tokens.positive, EventsStrings.owesYou)
          : (tokens.textPrimary, EventsStrings.pending);
      trailing = Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            MoneyFormat.format(row.remaining),
            maxLines: 1,
            softWrap: false,
            style: styles.rowAmount.copyWith(color: color),
          ),
          Text(
            label,
            style: styles.meta.copyWith(
              color: color == tokens.textPrimary ? tokens.textSecondary : null,
            ),
          ),
        ],
      );
    }

    final tile = InkWell(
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
              PersonAvatar(profile: profile, size: EventsMetrics.personAvatar),
              const SizedBox(width: EventsMetrics.personRowGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: styles.rowTitle,
                    ),
                    if (detail.isNotEmpty)
                      Text(
                        detail,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: styles.rowDetail,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: EventsMetrics.personRowGap),
              trailing,
            ],
          ),
        ),
      ),
    );
    return MergeSemantics(
      child: settled
          ? Opacity(opacity: EventsMetrics.paidOpacity, child: tile)
          : tile,
    );
  }
}
