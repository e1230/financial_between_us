import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_primary_button.dart';
import '../outings_metrics.dart';

/// Fixed bar at the bottom of the form (it rises with the keyboard): the
/// [summary] and the main button, disabled until the outing is valid.
class FormBottomBar extends StatelessWidget {
  const FormBottomBar({
    super.key,
    required this.summary,
    required this.label,
    required this.loadingLabel,
    required this.onPressed,
    required this.isLoading,
  });

  final Widget summary;
  final String label;
  final String loadingLabel;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final keyboardUp = MediaQuery.viewInsetsOf(context).bottom > 0;
    final bottom = keyboardUp
        ? OutingsMetrics.bottomBarTop
        : OutingsMetrics.bottomBarBottom + MediaQuery.paddingOf(context).bottom;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.background,
        border: Border(top: BorderSide(color: tokens.border)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          tokens.space3,
          OutingsMetrics.bottomBarTop,
          tokens.space3,
          bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            summary,
            const SizedBox(height: OutingsMetrics.bottomBarTop),
            FbuPrimaryButton(
              onPressed: onPressed,
              isLoading: isLoading,
              loadingSemanticsLabel: loadingLabel,
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}
