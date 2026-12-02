import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/app_settings.dart';
import '../../app_update/data/app_update_providers.dart';
import '../../app_update/domain/update_policy.dart';
import '../../app_update/presentation/update_available_dialog.dart';
import '../../groups/data/groups_providers.dart';
import '../../groups/data/invite_links.dart';
import '../../notifications/presentation/notifications_providers.dart';
import 'dialogs/join_group_dialog.dart';
import 'widgets/fbu_bottom_bar.dart';

/// Shell of the signed-in app: the current tab (each keeps its state) over
/// the bottom bar.
///
/// System back: in another tab it returns to Inicio; in Inicio it closes
/// the app.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  StatefulNavigationShell get navigationShell => widget.navigationShell;

  /// The update invitation is shown at most once per session.
  bool _updateInvited = false;

  @override
  void initState() {
    super.initState();
    // The first time someone reaches the Home: may we notify them?
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(notificationPermissionPromptProvider).askOnce().ignore();
      _openPendingInvite();
      _inviteToUpdate(ref.read(updateStatusProvider).value).ignore();
    });
  }

  /// Offers the newer build (dismissible) unless the user already said
  /// "Ahora no" to this very build.
  Future<void> _inviteToUpdate(UpdateStatus? status) async {
    if (_updateInvited || status is! UpdateOptional) return;
    _updateInvited = true;
    final config = status.config;
    final dismissed = ref.read(dismissedUpdateRepositoryProvider);
    if (await dismissed.read() == config.latestBuild) return;
    if (!mounted) return;
    final update = await showUpdateAvailableDialog(context, config);
    await dismissed.write(config.latestBuild);
    final url = config.updateUrl;
    if (update && url != null) {
      await ref.read(appSettingsProvider).openUrl(url);
    }
  }

  /// Starts joining the group of an invitation link the user opened (before
  /// signing in, or while the app was closed).
  void _openPendingInvite() {
    final code = ref.read(pendingInviteProvider.notifier).take();
    if (code == null) return;
    showJoinGroupDialog(context, initialCode: code).ignore();
  }

  void _go(ShellTab tab) => navigationShell.goBranch(
    tab.index,
    // Tapping the current tab again returns it to its first page.
    initialLocation: tab.index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    // An invitation opened while the app is running.
    ref.listen(pendingInviteProvider, (_, code) {
      if (code != null) _openPendingInvite();
    });
    ref.listen(updateStatusProvider, (_, status) {
      _inviteToUpdate(status.value).ignore();
    });
    final hasGroup = ref.watch(activeGroupProvider).value != null;
    final current = ShellTab.values[navigationShell.currentIndex];
    return BackButtonListener(
      onBackButtonPressed: () async {
        // Only when nothing (menu, dialog, popover) is on top of the shell.
        final isCurrent = ModalRoute.of(context)?.isCurrent ?? true;
        if (!isCurrent || current == ShellTab.home) return false;
        _go(ShellTab.home);
        return true;
      },
      child: Scaffold(
        extendBody: true,
        body: navigationShell,
        bottomNavigationBar: FbuBottomBar(
          current: current,
          hasGroup: hasGroup,
          onSelect: _go,
        ),
      ),
    );
  }
}
