import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../balances/presentation/widgets/person_avatar.dart';
import '../../../profile/data/profile_providers.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';

/// Who still owes: 24 dp avatars overlapping 6 dp, each with a 2 dp ring
/// of [ring], at most 3 and then "+N".
class PendingAvatars extends ConsumerWidget {
  const PendingAvatars({super.key, required this.uids, required this.ring});

  final List<String> uids;

  /// The color behind (the card).
  final Color ring;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    const size = OutingsMetrics.pendingAvatar;
    const ringWidth = OutingsMetrics.pendingAvatarRing;
    const step = size - OutingsMetrics.pendingAvatarOverlap;
    final shown = uids.take(OutingsMetrics.maxPendingAvatars).toList();
    final extra = uids.length - shown.length;
    final count = shown.length + (extra > 0 ? 1 : 0);
    if (count == 0) return const SizedBox.shrink();

    Widget ringed(Widget child) => Container(
      width: size + ringWidth * 2,
      height: size + ringWidth * 2,
      padding: const EdgeInsets.all(ringWidth),
      decoration: BoxDecoration(color: ring, shape: BoxShape.circle),
      child: child,
    );

    return ExcludeSemantics(
      child: SizedBox(
        width: step * (count - 1) + size + ringWidth * 2,
        height: size + ringWidth * 2,
        child: Stack(
          children: [
            for (var i = 0; i < shown.length; i++)
              Positioned(
                left: step * i,
                child: ringed(
                  PersonAvatar(
                    profile: ref.watch(userProfileProvider(shown[i])).value,
                    size: size,
                  ),
                ),
              ),
            if (extra > 0)
              Positioned(
                left: step * shown.length,
                child: ringed(
                  Container(
                    decoration: BoxDecoration(
                      color: tokens.surfaceVariant,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      OutingsStrings.morePending(extra),
                      maxLines: 1,
                      textScaler: TextScaler.noScaling,
                      style: styles.caption.copyWith(color: tokens.textPrimary),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
