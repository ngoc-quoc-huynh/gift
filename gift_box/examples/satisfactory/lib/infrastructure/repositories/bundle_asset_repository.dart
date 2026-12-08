import 'package:flutter/services.dart';
import 'package:gift_box_satisfactory/domain/repositories/asset_repository.dart';

final class const BundleAssetRepository(final AssetBundle _assetBundle)
    implements AssetRepository {
  static const _carouselImagePath = 'assets/images/carousel/';
  static const _carouselImageType = '.webp';
  static const _musicTapePath = 'assets/audios/music_tape/';
  static const _musicType = '.mp3';

  @override
  Future<List<String>> loadCarouselImagePaths() => _loadAssetPaths(
    prefix: _carouselImagePath,
    suffix: _carouselImageType,
  );

  @override
  Future<List<String>> loadMusicTapePaths() => _loadAssetPaths(
    prefix: _musicTapePath,
    suffix: _musicType,
  );

  Future<List<String>> _loadAssetPaths({
    required String prefix,
    required String suffix,
  }) async {
    final assetManifest = await AssetManifest.loadFromAssetBundle(
      _assetBundle,
    );

    return assetManifest
        .listAssets()
        .where((asset) => asset.startsWith(prefix) && asset.endsWith(suffix))
        .toList();
  }
}
