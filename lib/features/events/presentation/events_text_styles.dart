import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_breakpoints.dart';
import '../../../core/theme/app_tokens.dart';
import 'events_metrics.dart';

/// Text styles of the events module, derived from the app [TextTheme]:
/// Satoshi Bold for titles and Inter (tabular figures) for the rest.
/// Screens at least [AppBreakpoints.wide] wide scale everything about 7 %.
@immutable
class EventsTextStyles {
  const EventsTextStyles._({
    required this.title,
    required this.titleCollapsed,
    required this.sub,
    required this.cardName,
    required this.meta,
    required this.caption,
    required this.chip,
    required this.rowTitle,
    required this.rowDetail,
    required this.rowAmount,
    required this.emptyTitle,
    required this.emptyBody,
    required this.formTitle,
    required this.barTitle,
    required this.total,
    required this.summary,
    required this.detailName,
    required this.detailSub,
    required this.totalAmount,
    required this.link,
  });

  factory EventsTextStyles.of(BuildContext context) {
    final t = context.tokens;
    final theme = Theme.of(context).textTheme;
    final scale = MediaQuery.sizeOf(context).width >= AppBreakpoints.wide
        ? EventsMetrics.wideTypeScale
        : 1.0;
    final heading = theme.headlineLarge!.copyWith(color: t.textPrimary);
    final body = theme.bodyMedium!.copyWith(color: t.textPrimary);

    TextStyle head(double size, double lineHeight, {double spacing = 0}) =>
        heading.copyWith(
          fontSize: (size * scale).roundToDouble(),
          height: lineHeight / size,
          letterSpacing: spacing * size * scale,
        );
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
      title: head(
        EventsMetrics.titleSize,
        EventsMetrics.titleLineHeight,
        spacing: EventsMetrics.titleLetterSpacing,
      ),
      titleCollapsed: head(
        EventsMetrics.titleCollapsedSize,
        EventsMetrics.titleCollapsedLineHeight,
      ),
      sub: text(
        EventsMetrics.subSize,
        EventsMetrics.subLineHeight,
        color: t.textSecondary,
      ),
      cardName: text(
        EventsMetrics.nameSize,
        EventsMetrics.nameLineHeight,
        weight: FontWeight.w600,
      ),
      meta: text(
        EventsMetrics.metaSize,
        EventsMetrics.metaLineHeight,
        color: t.textSecondary,
      ),
      caption: text(
        EventsMetrics.captionSize,
        EventsMetrics.captionLineHeight,
        color: t.textSecondary,
      ),
      chip: text(
        EventsMetrics.captionSize,
        EventsMetrics.captionLineHeight,
        weight: FontWeight.w500,
      ),
      rowTitle: text(
        EventsMetrics.rowTitleSize,
        EventsMetrics.rowTitleLineHeight,
        weight: FontWeight.w500,
      ),
      rowDetail: text(
        EventsMetrics.metaSize,
        EventsMetrics.metaLineHeight,
        color: t.textSecondary,
      ),
      rowAmount: text(
        EventsMetrics.rowTitleSize,
        EventsMetrics.rowTitleLineHeight,
        weight: FontWeight.w600,
      ),
      emptyTitle: head(
        EventsMetrics.emptyTitleSize,
        EventsMetrics.emptyTitleLineHeight,
      ),
      emptyBody: text(
        EventsMetrics.emptyBodySize,
        EventsMetrics.emptyBodyLineHeight,
        color: t.textSecondary,
      ),
      formTitle: head(
        EventsMetrics.formTitleSize,
        EventsMetrics.formTitleLineHeight,
        spacing: EventsMetrics.titleLetterSpacing,
      ),
      barTitle: head(
        EventsMetrics.formBarTitleSize,
        EventsMetrics.formBarTitleLineHeight,
      ),
      total: text(
        EventsMetrics.totalSize,
        EventsMetrics.totalLineHeight,
        weight: FontWeight.w600,
      ),
      summary: text(
        EventsMetrics.summarySize,
        EventsMetrics.summaryLineHeight,
        color: t.textSecondary,
      ),
      detailName: head(
        EventsMetrics.detailNameSize,
        EventsMetrics.detailNameLineHeight,
      ),
      detailSub: text(
        EventsMetrics.detailSubSize,
        EventsMetrics.detailSubLineHeight,
        color: t.textSecondary,
      ),
      totalAmount: text(
        EventsMetrics.totalAmountSize,
        EventsMetrics.totalAmountLineHeight,
        weight: FontWeight.w600,
      ),
      link: text(
        EventsMetrics.rowTitleSize,
        EventsMetrics.rowTitleLineHeight,
        weight: FontWeight.w600,
        color: t.accent,
      ),
    );
  }

  /// "Eventos": Satoshi Bold 28/34.
  final TextStyle title;

  /// The title once the list scrolls: Satoshi Bold 20/26.
  final TextStyle titleCollapsed;

  /// "Low IQ Group · 7 abiertos": Inter 14/20 at 60 %.
  final TextStyle sub;

  /// Name on a card: Inter 16/22 w600.
  final TextStyle cardName;

  /// "22 nov · pagaste tú · 6 personas": Inter 13/18 at 60 %.
  final TextStyle meta;

  /// "$ 164.000 de $ 205.000": Inter 12/16 at 60 %.
  final TextStyle caption;

  /// The standing chip: Inter 12/16 w500.
  final TextStyle chip;

  /// Row names: Inter 15/20 w500.
  final TextStyle rowTitle;

  /// Row details: Inter 13/18 at 60 %.
  final TextStyle rowDetail;

  /// Row amounts: Inter 15/20 w600.
  final TextStyle rowAmount;

  /// "Aún no hay eventos": Satoshi 22/28.
  final TextStyle emptyTitle;

  /// Text of the empty state: Inter 16/24 at 60 %.
  final TextStyle emptyBody;

  /// "Nuevo evento": Satoshi Bold 28/34.
  final TextStyle formTitle;

  /// Name of the event in the bar of the form: Satoshi 18/24.
  final TextStyle barTitle;

  /// "Total de la cuenta" value: Inter 24/30 w600.
  final TextStyle total;

  /// Summary above "Crear evento": Inter 13/18 at 60 %.
  final TextStyle summary;

  /// Name in the detail: Satoshi 22/28.
  final TextStyle detailName;

  /// "22 nov · Low IQ Group": Inter 14/20 at 60 %.
  final TextStyle detailSub;

  /// Total of the bill in the detail: Inter 32/40 w600.
  final TextStyle totalAmount;

  /// "Marcar todos": Inter 15/20 w600 in green.
  final TextStyle link;
}
