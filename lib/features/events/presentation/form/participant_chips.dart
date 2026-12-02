import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../balances/presentation/widgets/person_avatar.dart';
import '../../../profile/data/profile_providers.dart';
import '../../../profile/domain/user_profile.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';

/// "PARTICIPANTES": one chip per member of the group (avatar and first
/// name). A checked one has a `surfaceVariant` fill and a 1.5 dp green
/// border; an unchecked one a 1.5 dp `border` and 60 % opacity. Border and
/// fill change in 150 ms and the avatar grows from 0.9 to 1 (only a fade
/// with `MediaQuery.disableAnimations`).
class ParticipantChips extends ConsumerWidget {
  const ParticipantChips({
    super.key,
    required this.uids,
    required this.checked,
    required this.me,
    required this.onToggle,
    this.enabled = true,
  });

  /// Everybody that can be checked, the user first.
  final List<String> uids;
  final Set<String> checked;
  final String me;
  final ValueChanged<String> onToggle;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Wrap(
      spacing: EventsMetrics.chipGap,
      runSpacing: EventsMetrics.chipGap,
      children: [
        for (final uid in uids)
          _Chip(
            key: ValueKey(uid),
            profile: ref.watch(userProfileProvider(uid)).value,
            isMe: uid == me,
            checked: checked.contains(uid),
            onTap: enabled ? () => onToggle(uid) : null,
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.profile,
    required this.isMe,
    required this.checked,
    required this.onTap,
  });

  final UserProfile? profile;
  final bool isMe;
  final bool checked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? EventsMetrics.reducedFade
        : EventsMetrics.chipSelect;
    final name = isMe ? EventsStrings.you : PersonNames.first(profile);
    return Semantics(
      checked: checked,
      enabled: onTap != null,
      label: EventsStrings.participantChip(name, checked),
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap!();
              },
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: EventsMetrics.touchTarget,
          ),
          child: Center(
            widthFactor: 1,
            child: AnimatedOpacity(
              duration: duration,
              opacity: checked ? 1 : EventsMetrics.uncheckedOpacity,
              child: AnimatedContainer(
                duration: duration,
                height: EventsMetrics.chipHeight,
                padding: const EdgeInsets.only(
                  left: EventsMetrics.chipPaddingStart,
                  right: EventsMetrics.chipPaddingEnd,
                ),
                decoration: ShapeDecoration(
                  color: checked ? tokens.surfaceVariant : Colors.transparent,
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: checked ? tokens.accent : tokens.border,
                      width: EventsMetrics.chipBorder,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedScale(
                      duration: duration,
                      scale: checked || reduceMotion
                          ? 1
                          : EventsMetrics.avatarStartScale,
                      child: PersonAvatar(
                        profile: profile,
                        size: EventsMetrics.chipAvatar,
                      ),
                    ),
                    SizedBox(width: tokens.space1),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: styles.chipName,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
