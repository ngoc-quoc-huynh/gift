abstract interface class AssetRepository {
  Future<List<String>> loadImagePaths();

  Future<List<String>> loadMusicTapePaths();
}
