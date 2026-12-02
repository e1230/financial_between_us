import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/user_palette.dart';
import '../events_strings.dart';

/// "Muy pronto": the calendar icon in a square, the title and a short
/// explanation. The state of the events module until it arrives.
class ComingSoonView extends StatelessWidget {
  const ComingSoonView({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final palette = context.userPalette;
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: tokens.space6 + tokens.space1,
          height: tokens.space6 + tokens.space1,
          decoration: BoxDecoration(
            color: palette.userTint,
            borderRadius: BorderRadius.circular(tokens.radiusCard),
          ),
          child: Icon(
            Icons.calendar_today_outlined,
            size: tokens.space3,
            color: palette.userSoft,
          ),
        ),
        SizedBox(height: tokens.space3),
        Semantics(
          header: true,
          child: Text(
            EventsStrings.soonTitle,
            style: theme.titleLarge!.copyWith(color: tokens.textPrimary),
          ),
        ),
        SizedBox(height: tokens.space1),
        Text(
          EventsStrings.soonText,
          style: theme.bodyMedium!.copyWith(color: tokens.textSecondary),
        ),
      ],
    );
  }
}
