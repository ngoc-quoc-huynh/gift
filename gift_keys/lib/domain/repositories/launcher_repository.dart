abstract interface class LauncherRepository {
  /// Logs and ignores failures, e.g. when no app can open [uri].
  Future<void> launchUri(Uri uri);
}
