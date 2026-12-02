import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../auth/data/auth_providers.dart';
import '../../profile/data/profile_providers.dart';
import 'installed_build.dart';

part 'client_build_stamp.g.dart';

/// Completes once the signed-in user's `appBuild` is up to date (or there
/// is no session). Background writers (membership index, push token) wait
/// for it so the security rules do not deny them while the stamp is still
/// in flight at the first sign-in.
///
/// Never fails: `stampClientBuild` logs its own errors.
@Riverpod(keepAlive: true)
Future<void> clientBuildStamp(Ref ref) async {
  final user = await ref.watch(authStateChangesProvider.future);
  if (user == null) return;
  final build = await ref.watch(installedBuildProvider.future);
  await ref
      .watch(userProfileRepositoryProvider)
      .stampClientBuild(user.uid, build);
}
