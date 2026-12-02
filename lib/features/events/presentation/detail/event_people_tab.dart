import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money_format.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../balances/presentation/widgets/person_avatar.dart';
import '../../../outings/presentation/outing_guests.dart';
import '../../domain/event_progress.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';

/// "Personas": what each one consumed against what they put, ordered by
/// balance from the highest. A row has the avatar, the name and the role
/// ("te deben", "debe poner", "a mano"), the signed balance (green or red)
/// and, below, a bar that grows from the center (to the right and green when
/// they are owed, to the left and red when they owe) with "Gastó $ X · puso
/// $ Y". Tapping a person opens their detail by section.
class EventPeopleTab extends ConsumerWidget {
  const EventPeopleTab({
    super.key,
    required this.progress,
    required this.onOpen,
  });

  final EventProgress progress;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context);
    final ledger = progress.ledger;
    final me = progress.me;
    // The people of the event, and anybody a section names.
    final uids = <String>{
      ...progress.event.participantUids,
      ...ledger.balance.keys,
    }.toList();
    uids.sort((a, b) {
      final byBalance = ledger.balanceOf(b).compareTo(ledger.balanceOf(a));
      return byBalance != 0 ? byBalance : a.compareTo(b);
    });
    final maxBalance = uids.fold(
      0,
      (max, uid) => math.max(max, ledger.balanceOf(uid).abs()),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.space1),
          child: Text(EventsStrings.peopleHelp, style: styles.hint),
        ),
        SizedBox(height: tokens.space2),
        Material(
          color: tokens.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.radiusPanel),
          ),
          child: Column(
            children: [
              for (final (i, uid) in uids.indexed) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: EventsMetrics.dividerInset,
                    color: tokens.border,
                  ),
                _PersonRow(
                  uid: uid,
                  me: me,
                  balance: ledger.balanceOf(uid),
                  spent: ledger.spentBy(uid),
                  paid: ledger.paidBy(uid),
                  maxBalance: maxBalance,
                  index: i,
                  onTap: () => onOpen(uid),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _PersonRow extends ConsumerWidget {
  const _PersonRow({
    required this.uid,
    required this.me,
    required this.balance,
    required this.spent,
    required this.paid,
    required this.maxBalance,
    required this.index,
    required this.onTap,
  });

  final String uid;
  final String me;
  final int balance;
  final int spent;
  final int paid;
  final int maxBalance;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context);
    final base = styles.base;
    final profile = outingPersonOf(context, ref, uid);
    final name = uid == me ? EventsStrings.you : PersonNames.full(profile);
    final role = balance > 0
        ? (uid == me ? EventsStrings.roleOwed : EventsStrings.roleOwedOther)
        : balance < 0
        ? EventsStrings.roleOwes
        : EventsStrings.roleEven;
    final color = balance > 0
        ? tokens.positive
        : balance < 0
        ? tokens.negative
        : tokens.textSecondary;
    final fraction = maxBalance == 0 ? 0.0 : balance.abs() / maxBalance;
    return Semantics(
      button: true,
      label: EventsStrings.balanceLabel(name, balance, spent, paid),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: EventsMetrics.personRowMinHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: EventsMetrics.rowPaddingH,
              vertical: EventsMetrics.rowPaddingV,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    PersonAvatar(
                      profile: profile,
                      size: EventsMetrics.personAvatar,
                    ),
                    const SizedBox(width: EventsMetrics.rowGap),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: base.rowTitle,
                          ),
                          Text(role, style: base.rowDetail),
                        ],
                      ),
                    ),
                    const SizedBox(width: EventsMetrics.rowGap),
                    Text(
                      MoneyFormat.signed(balance),
                      maxLines: 1,
                      softWrap: false,
                      style: styles.balance.copyWith(color: color),
                    ),
                  ],
                ),
                const SizedBox(height: EventsMetrics.rowGap / 2),
                Padding(
                  padding: const EdgeInsets.only(
                    left: EventsMetrics.personAvatar + EventsMetrics.rowGap,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _BalanceBar(
                        fraction: fraction,
                        positive: balance >= 0,
                        index: index,
                      ),
                      const SizedBox(height: EventsMetrics.rowGap / 3),
                      Text(
                        EventsStrings.spentPut(spent, paid),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: base.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A 4 dp track with a mark at the center; the fill grows from the center to
/// the right (green) or to the left (red) in 400 ms, [index] × 40 ms after
/// the others. Shown at once with `MediaQuery.disableAnimations`.
class _BalanceBar extends StatefulWidget {
  const _BalanceBar({
    required this.fraction,
    required this.positive,
    required this.index,
  });

  /// From 0 to 1 of the half track.
  final double fraction;
  final bool positive;
  final int index;

  @override
  State<_BalanceBar> createState() => _BalanceBarState();
}

class _BalanceBarState extends State<_BalanceBar> {
  bool _started = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(EventsMetrics.balanceStagger * widget.index, () {
      if (mounted) setState(() => _started = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final target = widget.fraction.clamp(0.0, 1.0);
    final value = reduceMotion || _started ? target : 0.0;
    final color = widget.positive ? tokens.positive : tokens.negative;
    return SizedBox(
      height: EventsMetrics.balanceTick,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final half = constraints.maxWidth / 2;
          return TweenAnimationBuilder<double>(
            tween: Tween(end: value),
            duration: reduceMotion ? Duration.zero : EventsMetrics.balanceGrow,
            curve: EventsMetrics.entryCurve,
            builder: (context, v, _) {
              final fill = half * v;
              return Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    top:
                        (EventsMetrics.balanceTick -
                            EventsMetrics.balanceBarHeight) /
                        2,
                    bottom:
                        (EventsMetrics.balanceTick -
                            EventsMetrics.balanceBarHeight) /
                        2,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        EventsMetrics.balanceBarHeight / 2,
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: ColoredBox(color: tokens.border),
                          ),
                          Positioned(
                            left: widget.positive ? half : half - fill,
                            width: fill,
                            top: 0,
                            bottom: 0,
                            child: ColoredBox(color: color),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: EventsMetrics.balanceTickWidth,
                    height: EventsMetrics.balanceTick,
                    color: tokens.iconMuted,
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
