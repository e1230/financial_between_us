import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import 'events_strings.dart';
import 'widgets/coming_soon_view.dart';

/// "Nuevo evento": a full-screen page with × and the "Muy pronto" state,
/// until the form of the events module arrives.
class NewEventScreen extends StatelessWidget {
  const NewEventScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final padding = MediaQuery.paddingOf(context);
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: tokens.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: padding.top + tokens.space1),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: EdgeInsets.only(right: tokens.space1),
              child: IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                tooltip: EventsStrings.close,
                icon: Icon(Icons.close, color: tokens.textPrimary),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                tokens.space3,
                tokens.space1,
                tokens.space3,
                padding.bottom + tokens.space3,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      EventsStrings.newEvent,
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
          ),
        ],
      ),
    );
  }
}
