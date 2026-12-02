import 'app_config.dart';

/// What the installed build must do given the remote [AppConfig].
sealed class UpdateStatus {
  const UpdateStatus();
}

/// The installed build is current, or the policy is unknown (fail-open).
final class UpToDate extends UpdateStatus {
  const UpToDate();
}

/// A newer build exists; the user may dismiss the invitation.
final class UpdateOptional extends UpdateStatus {
  const UpdateOptional(this.config);

  final AppConfig config;
}

/// The installed build is below `minBuild`: the app must not be used.
final class UpdateRequired extends UpdateStatus {
  const UpdateRequired(this.config);

  final AppConfig config;
}

/// Decides the [UpdateStatus] of [installedBuild].
///
/// Without a [config] (missing, unreadable or offline) the app keeps
/// working: a broken config must never lock everybody out.
UpdateStatus evaluateUpdate({required int installedBuild, AppConfig? config}) {
  if (config == null) return const UpToDate();
  if (installedBuild < config.minBuild) return UpdateRequired(config);
  if (installedBuild < config.latestBuild) return UpdateOptional(config);
  return const UpToDate();
}
