import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_primary_button.dart';
import '../../domain/section_icon.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';
import 'section_icon_box.dart';

/// "Aún no hay eventos": three section icons, the title, the explanation
/// and "Crear evento".
class EventsEmptyView extends StatelessWidget {
  const EventsEmptyView({super.key, required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context).base;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (final (i, kind) in const [
                SectionIconKind.lodging,
                SectionIconKind.transport,
                SectionIconKind.food,
              ].indexed) ...[
                if (i > 0) const SizedBox(width: EventsMetrics.emptyIconGap),
                SectionIconBox(
                  name: switch (kind) {
                    SectionIconKind.lodging => 'hospedaje',
                    SectionIconKind.transport => 'gasolina',
                    _ => 'comida',
                  },
                  size: EventsMetrics.emptyIcon,
                  iconSize: EventsMetrics.emptyIconSize,
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: tokens.space3),
        Semantics(
          header: true,
          child: Text(EventsStrings.emptyTitle, style: styles.emptyTitle),
        ),
        SizedBox(height: tokens.space1),
        Text(EventsStrings.emptyText, style: styles.emptyBody),
        SizedBox(height: tokens.space3),
        // As wide as its content, not the whole row.
        IntrinsicWidth(
          child: FbuPrimaryButton(
            onPressed: onCreate,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: tokens.space3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.event_outlined),
                  SizedBox(width: tokens.space1),
                  const Flexible(
                    child: Text(
                      EventsStrings.createEvent,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
