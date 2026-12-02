import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../home/presentation/widgets/arc_background.dart';
import 'events_strings.dart';
import 'widgets/coming_soon_view.dart';

/// "Eventos": the tab of the group events. Only the "Muy pronto" state for
/// now; the module arrives in a later stage.
class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final padding = MediaQuery.paddingOf(context);
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: tokens.background,
      body: Stack(
        children: [
          const Positioned.fill(child: ArcBackground()),
          SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              tokens.space3,
              padding.top + tokens.space2,
              tokens.space3,
              padding.bottom + tokens.space3,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    EventsStrings.title,
                    style: theme.headlineLarge!.copyWith(
                      color: tokens.textPrimary,
                    ),
                  ),
                ),
                SizedBox(height: tokens.space6 + tokens.space5),
                const ComingSoonView(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
