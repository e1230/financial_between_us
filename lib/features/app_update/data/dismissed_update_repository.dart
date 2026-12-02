import 'package:shared_preferences/shared_preferences.dart';

/// Remembers (per device) the newest build whose update invitation the user
/// dismissed, so it is not shown again until a newer one is published.
///
/// Stored in shared preferences, which are excluded from Android Auto
/// Backup.
class DismissedUpdateRepository {
  DismissedUpdateRepository(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const String dismissedBuildKey = 'fbu.dismissed_update_build';

  Future<int?> read() => _prefs.getInt(dismissedBuildKey);

  Future<void> write(int latestBuild) =>
      _prefs.setInt(dismissedBuildKey, latestBuild);
}
