import 'package:flutter/services.dart';
import 'package:gift_box_satisfactory/domain/repositories/asset_repository.dart';

final class const BundleAssetRepository(final AssetBundle _assetBundle)
    implements AssetRepository {
  static const _musicTapePath = 'assets/audios/music_tape/';
  static const _musicType = '.mp3';

  @override
  Future<List<String>> loadMusicTapePaths() async {
    final assetManifest = await AssetManifest.loadFromAssetBundle(
      _assetBundle,
    );

    return assetManifest
        .listAssets()
        .where(
          (asset) =>
              asset.startsWith(_musicTapePath) && asset.endsWith(_musicType),
        )
        .toList();
  }
}
