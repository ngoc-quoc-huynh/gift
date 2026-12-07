abstract interface class LauncherRepository {
  /// Opens [uri] in an external app.
  Future<void> openUri(Uri uri);
}
