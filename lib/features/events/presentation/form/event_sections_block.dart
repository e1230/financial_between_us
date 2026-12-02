import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/dashed_rounded_border.dart';
import '../../../balances/presentation/widgets/section_label.dart';
import '../../../outings/domain/group_outing.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';
import '../widgets/section_icon_box.dart';
import '../widgets/section_row.dart';

/// What a row of [EventSectionsBlock] shows.
final class SectionItem {
  const SectionItem({
    required this.id,
    required this.name,
    required this.payers,
    required this.total,
    this.photoUrl,
    this.hasPhotos = false,
  });

  /// Stable key of the row.
  final Object id;
  final String name;
  final List<OutingPayer> payers;
  final int total;
  final String? photoUrl;
  final bool hasPhotos;
}

/// "SECCIONES": with none, a dashed card that invites to add the first; with
/// some, "SECCIONES · N" and the total, a card with a row each (a long press
/// reorders them) and the dashed "+ Agregar sección" button.
class EventSectionsBlock extends StatelessWidget {
  const EventSectionsBlock({
    super.key,
    required this.items,
    required this.me,
    required this.enabled,
    required this.onAdd,
    required this.onTap,
    this.onReorder,
    this.onRemove,
  });

  final List<SectionItem> items;
  final String me;
  final bool enabled;
  final VoidCallback onAdd;
  final ValueChanged<int> onTap;

  /// `null` when the sections cannot be moved.
  final void Function(int oldIndex, int newIndex)? onReorder;

  /// Shows a × on each row (sections still in memory).
  final ValueChanged<int>? onRemove;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context).base;
    if (items.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionLabel(EventsStrings.sectionsLabel),
          CustomPaint(
            painter: DashedRoundedBorderPainter(
              color: tokens.outlineMuted,
              radius: EventsMetrics.dashedRadius,
              strokeWidth: EventsMetrics.dashedBorder,
            ),
            child: Padding(
              padding: const EdgeInsets.all(EventsMetrics.emptySectionsPadding),
              child: Column(
                children: [
                  ExcludeSemantics(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (final (i, name) in const [
                          'hospedaje',
                          'gasolina',
                          'mercado',
                        ].indexed) ...[
                          if (i > 0)
                            const SizedBox(
                              width: EventsMetrics.emptySectionsIconGap,
                            ),
                          SectionIconBox(
                            name: name,
                            size: EventsMetrics.emptySectionsIcon,
                            iconSize: EventsMetrics.emptySectionsIconIcon,
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: tokens.space2),
                  Text(
                    EventsStrings.emptySectionsTitle,
                    textAlign: TextAlign.center,
                    style: styles.rowTitle,
                  ),
                  SizedBox(height: tokens.space1 / 2),
                  Text(
                    EventsStrings.emptySectionsText,
                    textAlign: TextAlign.center,
                    style: styles.rowDetail,
                  ),
                  SizedBox(height: tokens.space1),
                  TextButton(
                    onPressed: enabled ? onAdd : null,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, EventsMetrics.touchTarget),
                    ),
                    child: Text(
                      EventsStrings.addSectionLink,
                      style: styles.link,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    final total = items.fold(0, (sum, s) => sum + s.total);
    final reorder = onReorder;
    final remove = onRemove;
    Widget row(int i) {
      final item = items[i];
      final tile = SectionRow(
        name: item.name,
        payers: item.payers,
        total: item.total,
        me: me,
        photoUrl: item.photoUrl,
        hasPhotos: item.hasPhotos,
        onTap: enabled ? () => onTap(i) : null,
        trailing: remove == null
            ? null
            : IconButton(
                tooltip: EventsStrings.removeSection,
                constraints: const BoxConstraints.tightFor(
                  width: EventsMetrics.touchTarget,
                  height: EventsMetrics.touchTarget,
                ),
                color: tokens.textSecondary,
                onPressed: enabled ? () => remove(i) : null,
                icon: const Icon(Icons.close),
              ),
      );
      final child = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (i > 0)
            Divider(
              height: 1,
              thickness: 1,
              indent: EventsMetrics.dividerInset,
              color: tokens.border,
            ),
          tile,
        ],
      );
      return reorder == null || !enabled
          ? KeyedSubtree(key: ValueKey(item.id), child: child)
          : ReorderableDelayedDragStartListener(
              key: ValueKey(item.id),
              index: i,
              child: child,
            );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(
          EventsStrings.sectionsSection(items.length),
          trailing: Text(
            EventsStrings.total(total),
            style: styles.sub.copyWith(
              fontSize: styles.caption.fontSize,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Material(
          color: tokens.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.radiusPanel),
          ),
          child: ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: items.length,
            onReorderStart: (_) => HapticFeedback.mediumImpact(),
            onReorderItem: (oldIndex, newIndex) {
              if (newIndex != oldIndex) reorder?.call(oldIndex, newIndex);
            },
            proxyDecorator: (child, index, animation) => Material(
              color: tokens.surfaceVariant,
              elevation: EventsMetrics.dragElevation,
              child: child,
            ),
            itemBuilder: (context, i) => row(i),
          ),
        ),
        SizedBox(height: tokens.space2),
        _AddSectionButton(enabled: enabled, onTap: onAdd),
        if (reorder != null && items.length > 1) ...[
          SizedBox(height: tokens.space1),
          Text(EventsStrings.reorderHint, style: styles.caption),
        ],
      ],
    );
  }
}

class _AddSectionButton extends StatelessWidget {
  const _AddSectionButton({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context).base;
    return Semantics(
      button: true,
      enabled: enabled,
      label: EventsStrings.addSection,
      excludeSemantics: true,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        child: CustomPaint(
          painter: DashedRoundedBorderPainter(
            color: tokens.outlineMuted,
            radius: tokens.radiusCard,
            strokeWidth: EventsMetrics.dashedBorder,
          ),
          child: SizedBox(
            height: EventsMetrics.addSectionHeight,
            child: Center(
              child: Text(
                EventsStrings.addSectionLink,
                style: styles.link.copyWith(
                  color: enabled ? tokens.accent : tokens.textDisabled,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
