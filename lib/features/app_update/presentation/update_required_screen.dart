import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/branding/fbu_emblem_geometry.dart';
import '../../../core/branding/fbu_logo.dart';
import '../../../core/platform/app_settings.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/fbu_primary_button.dart';
import '../domain/app_config.dart';
import 'update_strings.dart';

/// Full-screen block shown instead of the app when the installed build is
/// below `minBuild`. It has no way back: the only exit is updating.
///
/// With `updateUrl` it offers the download; without it, it asks the user to
/// request the new APK (the app is shared outside any store).
class UpdateRequiredScreen extends ConsumerWidget {
  const UpdateRequiredScreen({super.key, required this.config});

  final AppConfig config;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final url = config.updateUrl;
    final message = config.message;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: tokens.brandBackground,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(tokens.space3),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const FbuLogo(
                    size: FbuLogoMetrics.compactEmblemSize,
                    showWordmark: false,
                  ),
                  SizedBox(height: tokens.space4),
                  Semantics(
                    header: true,
                    child: Text(
                      UpdateStrings.requiredTitle,
                      style: textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: tokens.space1),
                  Text(
                    UpdateStrings.requiredBody(config.latestVersion),
                    style: textTheme.bodyMedium?.copyWith(
                      color: tokens.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (message != null) ...[
                    SizedBox(height: tokens.space1),
                    Text(
                      message,
                      style: textTheme.bodyMedium?.copyWith(
                        color: tokens.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  SizedBox(height: tokens.space3),
                  if (url != null)
                    FbuPrimaryButton(
                      onPressed: () =>
                          ref.read(appSettingsProvider).openUrl(url).ignore(),
                      child: const Text(UpdateStrings.download),
                    )
                  else
                    Text(
                      UpdateStrings.askForApk,
                      style: textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
