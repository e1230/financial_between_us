import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../events_metrics.dart';
import '../events_strings.dart';
import '../events_text_styles.dart';

/// Top of the event form: the camera on the left ([leading]), the name of
/// the event once the form scrolls ([showTitle], over the background with a
/// bottom border) and × on the right.
class FormTopBar extends StatelessWidget {
  const FormTopBar({
    super.key,
    required this.title,
    required this.showTitle,
    required this.onClose,
    this.leading,
  });

  /// The camera button (or the thumbnail of the photos).
  final Widget? leading;
  final String title;
  final bool showTitle;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = EventsTextStyles.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? EventsMetrics.reducedFade
        : EventsMetrics.summaryFade;
    return AnimatedContainer(
      duration: duration,
      padding: EdgeInsets.only(top: top),
      height: top + EventsMetrics.formBarHeight,
      decoration: BoxDecoration(
        color: showTitle
            ? tokens.background
            : tokens.background.withValues(alpha: 0),
        border: Border(
          bottom: BorderSide(
            color: showTitle
                ? tokens.border
                : tokens.border.withValues(alpha: 0),
          ),
        ),
      ),
      child: Row(
        children: [
          SizedBox(width: tokens.space1),
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: EventsMetrics.touchTarget,
              minHeight: EventsMetrics.touchTarget,
            ),
            child: leading,
          ),
          SizedBox(width: tokens.space2),
          Expanded(
            child: AnimatedOpacity(
              duration: duration,
              opacity: showTitle ? 1 : 0,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: styles.barTitle,
              ),
            ),
          ),
          IconButton(
            tooltip: EventsStrings.close,
            constraints: const BoxConstraints.tightFor(
              width: EventsMetrics.closeButton,
              height: EventsMetrics.closeButton,
            ),
            color: tokens.textPrimary,
            onPressed: onClose,
            icon: const Icon(Icons.close),
          ),
          SizedBox(width: tokens.space1),
        ],
      ),
    );
  }
}
