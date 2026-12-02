import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme_provider.dart';
import 'core/theme/app_tokens.dart';
import 'features/app_update/data/app_update_providers.dart';
import 'features/app_update/domain/update_policy.dart';
import 'features/app_update/presentation/update_required_screen.dart';
import 'features/auth/data/sign_in_tracker.dart';
import 'features/groups/data/groups_providers.dart';
import 'features/groups/data/invite_links.dart';
import 'features/notifications/presentation/background_handlers.dart';
import 'features/notifications/presentation/notification_listener.dart';
import 'features/notifications/presentation/notifications_providers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Edge-to-edge: draw behind transparent status and gesture navigation bars.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Push messages that arrive with the app in background or closed (it
  // only registers the handler; Firebase is not needed yet).
  FirebaseMessaging.onBackgroundMessage(onBackgroundPushMessage);

  // Firebase and .env are loaded by `appStartupProvider` while the splash
  // animation plays.
  runApp(const ProviderScope(child: FbuApp()));
}

class FbuApp extends ConsumerWidget {
  const FbuApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keeps the "has ever signed in" flag in sync for the whole session.
    ref.listen(signInTrackerProvider, (_, _) {});
    // Keeps `userGroups/{uid}` (who shares a group with whom) up to date.
    ref.listen(membershipIndexSyncProvider, (_, _) {});
    // This device's push token, and pushes received in foreground.
    ref.listen(pushSyncProvider, (_, _) {});
    // Group invitation links (opened by the Home, see `HomeShell`).
    ref.listen(inviteLinksSetupProvider, (_, _) {});
    // MaterialApp creates the MediaQuery, so read the setting from the
    // platform here.
    final reduceMotion = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    return MaterialApp.router(
      title: 'Financial Between Us',
      debugShowCheckedModeBanner: false,
      // The accent changes with the color of the signed-in user.
      theme: ref.watch(appThemeProvider),
      themeAnimationDuration: reduceMotion
          ? Duration.zero
          : AppTokens.dark.motionMedium,
      routerConfig: ref.watch(appRouterProvider),
      // Opens what a tapped notification points to.
      builder: (context, child) => _UpdateGate(
        child: NotificationRouteListener(
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// Covers every route with [UpdateRequiredScreen] while the installed build
/// is below the minimum one. The app underneath stays mounted (hidden) so it
/// comes back as it was if the requirement is lifted.
class _UpdateGate extends ConsumerWidget {
  const _UpdateGate({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(updateStatusProvider).value;
    final required = status is UpdateRequired ? status : null;
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(offstage: required != null, child: child),
        if (required != null) UpdateRequiredScreen(config: required.config),
      ],
    );
  }
}
