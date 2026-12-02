import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/fbu_dialog.dart';
import '../../balances/presentation/balances_text_styles.dart';
import '../domain/app_config.dart';
import 'update_strings.dart';

/// Invites the user to update. Completes with `true` when they choose
/// "Actualizar" (only offered when the config has an `updateUrl`), `false`
/// otherwise.
Future<bool> showUpdateAvailableDialog(
  BuildContext context,
  AppConfig config,
) async =>
    await showFbuDialog<bool>(
      context: context,
      builder: (_) => UpdateAvailableDialog(config: config),
    ) ??
    false;

/// The popup of [showUpdateAvailableDialog].
class UpdateAvailableDialog extends StatelessWidget {
  const UpdateAvailableDialog({super.key, required this.config});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = BalancesTextStyles.of(context);
    final title = UpdateStrings.availableTitle(config.latestVersion);
    final buttonStyle = TextButton.styleFrom(
      minimumSize: const Size(0, kMinInteractiveDimension),
      textStyle: Theme.of(context).textTheme.labelLarge,
    );
    return FbuDialog(
      semanticsLabel: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(title, style: styles.sheetTitle)),
          SizedBox(height: tokens.space1),
          Text(
            config.message ?? UpdateStrings.availableBody,
            style: styles.sheetSubtitle,
          ),
          SizedBox(height: tokens.space2),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: tokens.space1,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                style: buttonStyle.copyWith(
                  foregroundColor: WidgetStatePropertyAll(tokens.textPrimary),
                ),
                child: const Text(UpdateStrings.notNow),
              ),
              if (config.updateUrl != null)
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: buttonStyle.copyWith(
                    foregroundColor: WidgetStatePropertyAll(tokens.accent),
                  ),
                  child: const Text(UpdateStrings.update),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
