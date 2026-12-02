import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_breakpoints.dart';
import '../../../core/theme/app_tokens.dart';
import '../../outings/presentation/outings_text_styles.dart';
import 'events_metrics.dart';

/// Text styles of the events module: the ones of the outings (Satoshi Bold
/// titles, Inter with tabular figures) plus a few of its own. Screens at
/// least [AppBreakpoints.wide] wide scale everything about 7 %.
@immutable
class EventsTextStyles {
  const EventsTextStyles._({
    required this.base,
    required this.statLabel,
    required this.statValue,
    required this.tab,
    required this.hint,
    required this.balance,
    required this.sheetName,
    required this.chipName,
  });

  factory EventsTextStyles.of(BuildContext context) {
    final t = context.tokens;
    final base = OutingsTextStyles.of(context);
    final scale = MediaQuery.sizeOf(context).width >= AppBreakpoints.wide
        ? EventsMetrics.wideTypeScale
        : 1.0;
    final body = Theme.of(context).textTheme.bodyMedium!
        .copyWith(color: t.textPrimary);
    TextStyle text(
      double size,
      double lineHeight, {
      FontWeight weight = FontWeight.w400,
      Color? color,
    }) => body.copyWith(
      fontSize: (size * scale).roundToDouble(),
      height: lineHeight / size,
      fontWeight: weight,
      color: color ?? t.textPrimary,
    );
    return EventsTextStyles._(
      base: base,
      statLabel: text(13, 18, color: t.textSecondary),
      statValue: text(16, 22, weight: FontWeight.w600),
      tab: text(15, 20, weight: FontWeight.w500),
      hint: text(13, 18, color: t.textSecondary),
      balance: text(15, 20, weight: FontWeight.w600),
      sheetName: text(15, 20, weight: FontWeight.w500),
      chipName: text(14, 20, weight: FontWeight.w500),
    );
  }

  /// The styles shared with the outings (title, card name, chip, …).
  final OutingsTextStyles base;

  /// "Gastaste": Inter 13/18 at 60 %.
  final TextStyle statLabel;

  /// "$ 225.000" of the summary columns: Inter 16/22 w600.
  final TextStyle statValue;

  /// Label of a tab: Inter 15/20 w500.
  final TextStyle tab;

  /// Help texts: Inter 13/18 at 60 %.
  final TextStyle hint;

  /// "+$ 375.000" of a person: Inter 15/20 w600.
  final TextStyle balance;

  /// Names in the section sheet: Inter 15/20 w500.
  final TextStyle sheetName;

  /// First name in a participant chip: Inter 14/20 w500.
  final TextStyle chipName;
}
