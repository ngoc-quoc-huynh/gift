abstract interface class AssetRepository {
  const AssetRepository();

  Future<List<String>> loadImagePaths();

  Future<List<String>> loadMusicTapePaths();
}
