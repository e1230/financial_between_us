import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../domain/event_progress.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';

/// Text of a [EventStanding] ("Te deben $ 41.000").
String standingText(EventStanding standing) => switch (standing.kind) {
  EventStandingKind.owedToYou => EventsStrings.owedToYou(standing.amount),
  EventStandingKind.youOwe => EventsStrings.youOwe(standing.amount),
  EventStandingKind.sharePaid => EventsStrings.sharePaid,
  EventStandingKind.notParticipant => EventsStrings.notParticipant,
  EventStandingKind.closed => EventsStrings.closed,
};

/// The pill with where the user stands: green over green at 12 % when they
/// are owed, red over red at 12 % when they owe, and 60 % over white at 8 %
/// otherwise. Cross-fades when it changes (250 ms).
class EventStatusChip extends StatelessWidget {
  const EventStatusChip({super.key, required this.standing});

  final EventStanding standing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context);
    final (Color fg, Color bg) = switch (standing.kind) {
      EventStandingKind.owedToYou => (
        tokens.positive,
        tokens.positive.withValues(alpha: EventsMetrics.semanticTint),
      ),
      EventStandingKind.youOwe => (
        tokens.negative,
        tokens.negative.withValues(alpha: EventsMetrics.semanticTint),
      ),
      _ => (
        tokens.textSecondary,
        tokens.textPrimary.withValues(alpha: EventsMetrics.neutralTint),
      ),
    };
    final text = standingText(standing);
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? EventsMetrics.reducedFade
          : EventsMetrics.chipSwap,
      child: DecoratedBox(
        key: ValueKey(text),
        decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: EventsMetrics.chipPaddingH,
            vertical: EventsMetrics.chipPaddingV,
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
    final styles = EventsTextStyles.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: tokens.negative.withValues(alpha: EventsMetrics.semanticTint),
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: EventsMetrics.chipPaddingH,
          vertical: EventsMetrics.chipPaddingV,
        ),
        child: Text(
          EventsStrings.rejectedShare,
          maxLines: 1,
          softWrap: false,
          style: styles.chip.copyWith(color: tokens.negative),
        ),
      ),
    );
  }
}
