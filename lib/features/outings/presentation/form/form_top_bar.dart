import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';

/// Top of the bill form: the camera on the left ([leading]), the name of
/// the outing once the form scrolls ([showTitle], over the background with a
/// bottom border) and × on the right.
class FormTopBar extends StatelessWidget {
  const FormTopBar({
    super.key,
    required this.title,
    required this.showTitle,
    required this.onClose,
    this.leading,
    this.subtitle,
  });

  /// The camera button (or the thumbnail of the photos).
  final Widget? leading;
  final String title;

  /// A small line above the [title] (the event of a section).
  final String? subtitle;
  final bool showTitle;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? OutingsMetrics.reducedFade
        : OutingsMetrics.summaryFade;
    return AnimatedContainer(
      duration: duration,
      padding: EdgeInsets.only(top: top),
      height: top + OutingsMetrics.formBarHeight,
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
              minWidth: OutingsMetrics.touchTarget,
              minHeight: OutingsMetrics.touchTarget,
            ),
            child: leading,
          ),
          SizedBox(width: tokens.space2),
          Expanded(
            child: AnimatedOpacity(
              duration: duration,
              opacity: showTitle ? 1 : 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (subtitle case final line?)
                    Text(
                      line,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: styles.caption,
                    ),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: styles.barTitle,
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: OutingsStrings.close,
            constraints: const BoxConstraints.tightFor(
              width: OutingsMetrics.closeButton,
              height: OutingsMetrics.closeButton,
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
