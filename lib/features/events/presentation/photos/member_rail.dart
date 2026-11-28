import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money_format.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../balances/presentation/widgets/person_avatar.dart';
import '../../../profile/data/profile_providers.dart';
import '../event_labels.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';

/// The members of the group on the right of the price editor: each avatar
/// with a ring of their color when chosen, how many boxes they have and
/// their total. Tapping one chooses them to mark (again, stops marking).
class MemberRail extends ConsumerWidget {
  const MemberRail({
    super.key,
    required this.members,
    required this.me,
    required this.selected,
    required this.counts,
    required this.totals,
    required this.onSelect,
  });

  final List<String> members;
  final String me;
  final String? selected;
  final Map<String, int> counts;
  final Map<String, int> totals;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    return SizedBox(
      width: EventsMetrics.railWidth,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(vertical: tokens.space2),
        itemCount: members.length,
        separatorBuilder: (_, _) =>
            const SizedBox(height: EventsMetrics.railGap),
        itemBuilder: (context, i) => _RailMember(
          uid: members[i],
          me: me,
          selected: members[i] == selected,
          count: counts[members[i]] ?? 0,
          total: totals[members[i]] ?? 0,
          onTap: () => onSelect(members[i]),
        ),
      ),
    );
  }
}

class _RailMember extends ConsumerWidget {
  const _RailMember({
    required this.uid,
    required this.me,
    required this.selected,
    required this.count,
    required this.total,
    required this.onTap,
  });

  final String uid;
  final String me;
  final bool selected;
  final int count;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context);
    final profile = ref.watch(userProfileProvider(uid)).value;
    final color = Color(profile?.colorValue ?? tokens.accent.toARGB32());
    final first = firstNameOf(ref, uid, me: me);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? EventsMetrics.reducedFade
        : EventsMetrics.editedFade;
    return Semantics(
      button: true,
      selected: selected,
      label: EventsStrings.memberRail(
        uid == me ? EventsStrings.you : PersonNames.full(profile),
        count,
        total,
      ),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: tokens.space1 / 2),
          child: Column(
            children: [
              SizedBox.square(
                dimension:
                    EventsMetrics.railAvatar + EventsMetrics.railRing * 4,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    AnimatedContainer(
                      duration: duration,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected ? color : Colors.transparent,
                          width: EventsMetrics.railRing,
                        ),
                      ),
                      padding: const EdgeInsets.all(EventsMetrics.railRing),
                      child: PersonAvatar(
                        profile: profile,
                        size: EventsMetrics.railAvatar,
                      ),
                    ),
                    if (count > 0)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: EventsMetrics.railBadge,
                            minHeight: EventsMetrics.railBadge,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: EventsMetrics.chipPaddingV,
                          ),
                          decoration: ShapeDecoration(
                            color: color,
                            shape: StadiumBorder(
                              side: BorderSide(
                                color: tokens.background,
                                width: EventsMetrics.counterRing,
                              ),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$count',
                            textScaler: TextScaler.noScaling,
                            style: styles.chip.copyWith(color: tokens.onAccent),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  first,
                  maxLines: 1,
                  style: styles.caption.copyWith(
                    color: selected ? tokens.textPrimary : tokens.textSecondary,
                  ),
                ),
              ),
              if (total > 0)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    MoneyFormat.format(total),
                    maxLines: 1,
                    style: styles.chip.copyWith(color: color),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
