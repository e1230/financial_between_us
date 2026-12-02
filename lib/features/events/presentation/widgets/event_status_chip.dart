import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/user_palette.dart';
import '../../domain/event_progress.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';

/// Text of an [EventPhase] ("Abierto").
String phaseText(EventPhase phase) => switch (phase) {
  EventPhase.open => EventsStrings.open,
  EventPhase.closed => EventsStrings.closed,
  EventPhase.settled => EventsStrings.settled,
};

/// Text of an [EventStanding] ("Te deben $ 41.000").
String? standingText(EventStanding? standing) => switch (standing) {
  null => null,
  EventStanding(kind: EventStandingKind.owedProjected, :final amount) =>
    EventsStrings.owedProjected(amount),
  EventStanding(kind: EventStandingKind.oweProjected, :final amount) =>
    EventsStrings.oweProjected(amount),
  EventStanding(kind: EventStandingKind.owed, :final amount) =>
    EventsStrings.owed(amount),
  EventStanding(kind: EventStandingKind.owe, :final amount) =>
    EventsStrings.owe(amount),
  EventStanding(kind: EventStandingKind.even) => EventsStrings.even,
  EventStanding(kind: EventStandingKind.notParticipant) =>
    EventsStrings.notParticipant,
};

/// The pill with the state of an event: "● Abierto" (user tint, with a dot
/// that pulses softly), "Cerrado" (white at 8 %) or "Saldado" (white at
/// 8 %, text at 60 %). Cross-fades when it changes (250 ms).
class EventPhaseChip extends StatelessWidget {
  const EventPhaseChip({super.key, required this.phase});

  final EventPhase phase;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final palette = context.userPalette;
    final styles = EventsTextStyles.of(context).base;
    final (Color fg, Color bg) = switch (phase) {
      EventPhase.open => (palette.userSoft, palette.userTint),
      EventPhase.closed => (
        tokens.textPrimary,
        tokens.textPrimary.withValues(alpha: EventsMetrics.neutralTint),
      ),
      EventPhase.settled => (
        tokens.textSecondary,
        tokens.textPrimary.withValues(alpha: EventsMetrics.neutralTint),
      ),
    };
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? EventsMetrics.reducedFade
          : EventsMetrics.chipSwap,
      child: DecoratedBox(
        key: ValueKey(phase),
        decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: EventsMetrics.chipPaddingH,
            vertical: EventsMetrics.chipPaddingV,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (phase == EventPhase.open) ...[
                _PulsingDot(color: fg),
                SizedBox(width: tokens.space1),
              ],
              Text(
                phaseText(phase),
                maxLines: 1,
                softWrap: false,
                style: styles.chip.copyWith(color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A 6 dp dot whose opacity goes 1 → 0.4 and back (1.6 s); still with
/// `MediaQuery.disableAnimations`.
// DECISIÓN: it pulses [EventsMetrics.dotPulses] times and then rests: an
// endless animation keeps the screen redrawing (battery) and never lets
// widget tests settle.
class _PulsingDot extends StatefulWidget {
  const _PulsingDot({required this.color});

  final Color color;

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: EventsMetrics.dotPulse,
  );
  late final Animation<double> _opacity = Tween(
    begin: 1.0,
    end: EventsMetrics.dotPulseLow,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine));
  bool _running = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce && _running) {
      _controller.stop();
      _controller.value = 0;
      _running = false;
    } else if (!reduce && !_running) {
      _controller.repeat(reverse: true, count: EventsMetrics.dotPulses);
      _running = true;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: FadeTransition(
      opacity: _opacity,
      child: Container(
        width: EventsMetrics.statusDot,
        height: EventsMetrics.statusDot,
        decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
      ),
    ),
  );
}

/// The pill with where the user stands: green over green at 12 % when they
/// are owed, red over red at 12 % when they owe, and 60 % over white at 8 %
/// otherwise.
class EventStandingChip extends StatelessWidget {
  const EventStandingChip({super.key, required this.standing});

  final EventStanding standing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context).base;
    final owed =
        standing.kind == EventStandingKind.owed ||
        standing.kind == EventStandingKind.owedProjected;
    final owe =
        standing.kind == EventStandingKind.owe ||
        standing.kind == EventStandingKind.oweProjected;
    final (Color fg, Color bg) = owed
        ? (
            tokens.positive,
            tokens.positive.withValues(alpha: EventsMetrics.semanticTint),
          )
        : owe
        ? (
            tokens.negative,
            tokens.negative.withValues(alpha: EventsMetrics.semanticTint),
          )
        : (
            tokens.textSecondary,
            tokens.textPrimary.withValues(alpha: EventsMetrics.neutralTint),
          );
    return DecoratedBox(
      decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: EventsMetrics.chipPaddingH,
          vertical: EventsMetrics.chipPaddingV,
        ),
        child: Text(
          standingText(standing) ?? '',
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: styles.chip.copyWith(color: fg),
        ),
      ),
    );
  }
}
