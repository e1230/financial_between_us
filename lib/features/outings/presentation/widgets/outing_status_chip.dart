import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../domain/outing_progress.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';

/// Text of a [OutingStanding] ("Te deben $ 41.000").
String standingText(OutingStanding standing) => switch (standing.kind) {
  OutingStandingKind.owedToYou => OutingsStrings.owedToYou(standing.amount),
  OutingStandingKind.youOwe => OutingsStrings.youOwe(standing.amount),
  OutingStandingKind.sharePaid => OutingsStrings.sharePaid,
  OutingStandingKind.notParticipant => OutingsStrings.notParticipant,
  OutingStandingKind.closed => OutingsStrings.closed,
};

/// The pill with where the user stands: green over green at 12 % when they
/// are owed, red over red at 12 % when they owe, and 60 % over white at 8 %
/// otherwise. Cross-fades when it changes (250 ms).
class OutingStatusChip extends StatelessWidget {
  const OutingStatusChip({super.key, required this.standing});

  final OutingStanding standing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final (Color fg, Color bg) = switch (standing.kind) {
      OutingStandingKind.owedToYou => (
        tokens.positive,
        tokens.positive.withValues(alpha: OutingsMetrics.semanticTint),
      ),
      OutingStandingKind.youOwe => (
        tokens.negative,
        tokens.negative.withValues(alpha: OutingsMetrics.semanticTint),
      ),
      _ => (
        tokens.textSecondary,
        tokens.textPrimary.withValues(alpha: OutingsMetrics.neutralTint),
      ),
    };
    final text = standingText(standing);
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? OutingsMetrics.reducedFade
          : OutingsMetrics.chipSwap,
      child: DecoratedBox(
        key: ValueKey(text),
        decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: OutingsMetrics.chipPaddingH,
            vertical: OutingsMetrics.chipPaddingV,
          ),
          child: Text(
            text,
            maxLines: 1,
            softWrap: false,
            style: styles.chip.copyWith(color: fg),
          ),
        ),
      ),
    );
  }
}

/// A red pill: "Rechazó su parte".
class RejectedChip extends StatelessWidget {
  const RejectedChip({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: tokens.negative.withValues(alpha: OutingsMetrics.semanticTint),
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: OutingsMetrics.chipPaddingH,
          vertical: OutingsMetrics.chipPaddingV,
        ),
        child: Text(
          OutingsStrings.rejectedShare,
          maxLines: 1,
          softWrap: false,
          style: styles.chip.copyWith(color: tokens.negative),
        ),
      ),
    );
  }
}
