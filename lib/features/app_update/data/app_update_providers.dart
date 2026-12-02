import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/data/firestore_providers.dart';
import '../../../core/startup/app_startup.dart';
import '../domain/update_policy.dart';
import 'app_config_repository.dart';
import 'dismissed_update_repository.dart';
import 'installed_build.dart';

part 'app_update_providers.g.dart';

@Riverpod(keepAlive: true)
AppConfigRepository appConfigRepository(Ref ref) =>
    FirestoreAppConfigRepository(ref.watch(firebaseFirestoreProvider));

@Riverpod(keepAlive: true)
DismissedUpdateRepository dismissedUpdateRepository(Ref ref) =>
    DismissedUpdateRepository(SharedPreferencesAsync());

/// What the installed build must do, live: it changes the moment the
/// remote policy is edited.
///
/// Waits for app startup (Firebase). Without a readable policy it is
/// [UpToDate].
@Riverpod(keepAlive: true)
Stream<UpdateStatus> updateStatus(Ref ref) async* {
  final installed = await ref.watch(installedBuildProvider.future);
  await ref.watch(appStartupProvider.future);
  yield* ref
      .watch(appConfigRepositoryProvider)
      .watch()
      .map(
        (config) => evaluateUpdate(installedBuild: installed, config: config),
      );
}
