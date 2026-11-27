abstract interface class LauncherRepository {
  const LauncherRepository();

  Future<void> launchUri(Uri uri);
}
