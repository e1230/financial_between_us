import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/user_palette.dart';
import '../../../../core/widgets/fbu_primary_button.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';

/// "Aún no hay salidas": the outing icon in a 56 dp square, the title, the
/// explanation and "Crear salida".
class OutingsEmptyView extends StatelessWidget {
  const OutingsEmptyView({super.key, required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final palette = context.userPalette;
    final styles = OutingsTextStyles.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: OutingsMetrics.emptyIcon,
          height: OutingsMetrics.emptyIcon,
          decoration: BoxDecoration(
            color: palette.userTint,
            borderRadius: BorderRadius.circular(tokens.radiusCard),
          ),
          child: Icon(
            Icons.calendar_today_outlined,
            size: OutingsMetrics.emptyIconSize,
            color: palette.userSoft,
          ),
        ),
        SizedBox(height: tokens.space3),
        Semantics(
          header: true,
          child: Text(OutingsStrings.emptyTitle, style: styles.emptyTitle),
        ),
        SizedBox(height: tokens.space1),
        Text(OutingsStrings.emptyText, style: styles.emptyBody),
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
                      OutingsStrings.createOuting,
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
