import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';

/// The tabs of the detail.
enum EventTab {
  sections,
  people,
  settlement;

  String get label => switch (this) {
    EventTab.sections => EventsStrings.tabSections,
    EventTab.people => EventsStrings.tabPeople,
    EventTab.settlement => EventsStrings.tabSettlement,
  };
}

/// Three tabs in a 44 dp pill: the selected one is a `textPrimary` pill with
/// dark text that slides to the next one in 250 ms (still with
/// `MediaQuery.disableAnimations`).
class EventTabs extends StatelessWidget {
  const EventTabs({super.key, required this.selected, required this.onSelect});

  final EventTab selected;
  final ValueChanged<EventTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final count = EventTab.values.length;
    final slot = 2 / (count - 1);
    return Container(
      constraints: const BoxConstraints(minHeight: EventsMetrics.tabsHeight),
      padding: const EdgeInsets.all(EventsMetrics.tabsPadding),
      decoration: ShapeDecoration(
        color: tokens.surface,
        shape: const StadiumBorder(),
      ),
      child: SizedBox(
        height: EventsMetrics.tabsHeight - EventsMetrics.tabsPadding * 2,
        child: Stack(
          children: [
            AnimatedAlign(
              duration: reduceMotion ? Duration.zero : EventsMetrics.tabSlide,
              curve: EventsMetrics.slideCurve,
              alignment: Alignment(-1 + slot * selected.index, 0),
              child: FractionallySizedBox(
                widthFactor: 1 / count,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: tokens.textPrimary,
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                for (final tab in EventTab.values)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: tab == selected,
                      label: tab.label,
                      excludeSemantics: true,
                      child: InkWell(
                        customBorder: const StadiumBorder(),
                        onTap: () => onSelect(tab),
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: reduceMotion
                                ? Duration.zero
                                : EventsMetrics.tabSlide,
                            style: styles.tab.copyWith(
                              color: tab == selected
                                  ? tokens.background
                                  : tokens.textSecondary,
                            ),
                            child: Text(
                              tab.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
