import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/startup/app_startup.dart';
import '../../../core/startup/app_version.dart';
import '../../../core/startup/initial_destination.dart';
import '../../../core/theme/app_theme.dart';
import '../../app_update/data/app_update_providers.dart';
import '../../notifications/presentation/notifications_providers.dart';
import '../../onboarding/presentation/walkthrough_pages.dart';
import 'fbu_splash_animation.dart';
import 'startup_error_view.dart';

/// First screen of the app: plays the animated splash while app startup runs
/// and the [InitialDestination] is resolved, then replaces itself with it.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  /// How long the splash waits for the update policy before moving on
  /// (fail-open: a slow or unreachable policy never traps the user).
  static const Duration updateCheckTimeout = Duration(seconds: 4);

  bool _precached = false;
  bool _updateCheckTimedOut = false;
  Timer? _updateCheckTimer;

  @override
  void initState() {
    super.initState();
    _updateCheckTimer = Timer(updateCheckTimeout, () {
      if (mounted) setState(() => _updateCheckTimedOut = true);
    });
  }

  @override
  void dispose() {
    _updateCheckTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The first walkthrough photo must be ready when the splash fades out.
    if (!_precached) {
      _precached = true;
      precacheImage(walkthroughPages.first.imageProvider(context), context);
    }
  }

  void _retry() {
    ref
      ..invalidate(appStartupProvider)
      ..invalidate(initialDestinationProvider);
  }

  void _navigate(InitialDestination destination) {
    // A notification that launched the app (with a session) is only
    // honored on the way to the Home; elsewhere it is dropped.
    final notification = ref
        .read(pendingNotificationRouteProvider.notifier)
        .take();
    // DECISIÓN: `go` replaces the stack, so back never returns to the splash.
    // A notification route builds its own stack (e.g. Saldos → person).
    context.go(switch (destination) {
      InitialDestination.home => notification ?? AppRoutes.home,
      InitialDestination.walkthrough => AppRoutes.walkthrough,
      InitialDestination.welcome => AppRoutes.welcome,
      InitialDestination.chooseNickname => AppRoutes.chooseUsername,
      InitialDestination.completeProfile => AppRoutes.completeProfile,
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(initialDestinationProvider, (previous, next) {
      if (next case AsyncError(:final error, :final stackTrace)) {
        developer.log(
          'App startup failed',
          name: 'fbu.startup',
          error: error,
          stackTrace: stackTrace,
        );
      }
    });

    final destination = ref.watch(initialDestinationProvider);
    // Wait for the first update status, so the Home is never shown for an
    // instant before the blocking screen covers it.
    final update = ref.watch(updateStatusProvider);
    final updateChecked =
        update.hasValue || update.hasError || _updateCheckTimedOut;
    final version = ref.watch(appVersionProvider).value;
    // The splash is the brand: always the brand green, never the user's
    // color (the app theme switches to it as soon as the profile loads).
    return Theme(
      data: AppTheme.dark,
      child: destination.hasError && !destination.isLoading
          ? StartupErrorView(onRetry: _retry)
          : FbuSplashAnimation(
              ready:
                  destination.hasValue &&
                  !destination.isLoading &&
                  updateChecked,
              onFinished: () => _navigate(destination.requireValue),
              caption: version == null ? null : 'Versión $version',
            ),
    );
  }
}
