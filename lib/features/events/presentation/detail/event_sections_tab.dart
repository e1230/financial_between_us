import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../balances/presentation/widgets/staggered_entry.dart';
import '../../domain/event_progress.dart';
import '../../domain/group_event.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';
import '../widgets/section_row.dart';

/// The sections of the event: a card with a 72 dp row each (icon or photo,
/// name, who paid, total and "tu parte"). A new row enters with a fade and a
/// rise; tapping one opens its sheet.
class EventSectionsTab extends StatelessWidget {
  const EventSectionsTab({
    super.key,
    required this.progress,
    required this.onOpen,
  });

  final EventProgress progress;
  final ValueChanged<EventSection> onOpen;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context).base;
    final sections = progress.sections;
    if (sections.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: tokens.space1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(EventsStrings.noSections, style: styles.rowTitle),
            SizedBox(height: tokens.space1 / 2),
            Text(EventsStrings.noSectionsText, style: styles.rowDetail),
          ],
        ),
      );
    }
    final me = progress.me;
    return Material(
      color: tokens.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radiusPanel),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, section) in sections.indexed) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: EventsMetrics.dividerInset,
                color: tokens.border,
              ),
            StaggeredEntry(
              key: ValueKey(section.id),
              index: i,
              duration: EventsMetrics.cardEntry,
              stagger: EventsMetrics.cardStagger,
              offset: EventsMetrics.cardEntryOffset,
              child: SectionRow(
                name: section.name,
                payers: section.payers,
                total: section.total,
                me: me,
                photoUrl: section.cover?.url,
                hasPhotos: section.photos.isNotEmpty,
                detail: switch (section.shareOf(me)) {
                  final share? => EventsStrings.yourShare(share),
                  null => EventsStrings.notIn,
                },
                onTap: () => onOpen(section),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
