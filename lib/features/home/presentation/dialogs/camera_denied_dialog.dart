import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/platform/app_settings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/fbu_dialog.dart';
import '../../../../core/widgets/fbu_primary_button.dart';
import '../home_strings.dart';
import 'dialog_parts.dart';

/// Explains why the camera is needed after the permission was denied, and
/// offers the app settings (Android no longer asks after "Don't ask again").
Future<void> showCameraDeniedDialog(BuildContext context) =>
    showFbuDialog<void>(
      context: context,
      builder: (_) => const CameraDeniedDialog(),
    );

class CameraDeniedDialog extends ConsumerWidget {
  const CameraDeniedDialog({super.key});

  Future<void> _openSettings(BuildContext context, WidgetRef ref) async {
    final settings = ref.read(appSettingsProvider);
    Navigator.of(context).pop();
    try {
      await settings.open();
    } catch (error, stackTrace) {
      developer.log(
        'Could not open the app settings',
        name: 'fbu.permissions',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    return FbuDialog(
      semanticsLabel: HomeStrings.cameraDeniedTitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const DialogHeading(
            title: HomeStrings.cameraDeniedTitle,
            subtitle: HomeStrings.cameraDeniedText,
          ),
          SizedBox(height: tokens.space3),
          FbuPrimaryButton(
            onPressed: () => _openSettings(context, ref),
            child: const Text(HomeStrings.openSettings),
          ),
          SizedBox(height: tokens.space1),
          DialogCancelButton(
            onPressed: Navigator.of(context).pop,
            label: HomeStrings.notNow,
          ),
        ],
      ),
    );
  }
}
