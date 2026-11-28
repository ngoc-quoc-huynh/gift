abstract interface class NativeApi {
  const NativeApi();

  Future<void> openUrl(Uri uri);

  Future<List<String>> loadImagePaths();

  Future<List<String>> loadMusicTape();

  Future<void> vibrate();
}
