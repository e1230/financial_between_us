import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/user_palette.dart';
import '../../../../core/widgets/fbu_primary_button.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';

/// "Aún no hay eventos": the event icon in a 56 dp square, the title, the
/// explanation and "Crear evento".
class EventsEmptyView extends StatelessWidget {
  const EventsEmptyView({super.key, required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final palette = context.userPalette;
    final styles = EventsTextStyles.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: EventsMetrics.emptyIcon,
          height: EventsMetrics.emptyIcon,
          decoration: BoxDecoration(
            color: palette.userTint,
            borderRadius: BorderRadius.circular(tokens.radiusCard),
          ),
          child: Icon(
            Icons.calendar_today_outlined,
            size: EventsMetrics.emptyIconSize,
            color: palette.userSoft,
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
                  const Icon(Icons.calendar_today_outlined),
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
