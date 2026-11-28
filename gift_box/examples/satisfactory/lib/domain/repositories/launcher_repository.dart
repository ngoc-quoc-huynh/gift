abstract interface class LauncherRepository {
  const LauncherRepository();

  /// Opens [uri] in an external app.
  Future<void> openUri(Uri uri);
}
