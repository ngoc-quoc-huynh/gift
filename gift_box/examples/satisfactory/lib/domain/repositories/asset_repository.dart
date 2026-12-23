abstract interface class AssetRepository {
  Future<List<String>> loadMusicTapePaths();
}
