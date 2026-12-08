abstract interface class AssetRepository {
  Future<List<String>> loadCarouselImagePaths();

  Future<List<String>> loadMusicTapePaths();
}
