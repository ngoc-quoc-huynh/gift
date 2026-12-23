import 'package:flutter/services.dart';
import 'package:gift_box/src/domain/repositories/carousel_image_repository.dart';

/// Lists the photos that the app bundles in `assets/images/carousel/`.
final class const BundleCarouselImageRepository(final AssetBundle _assetBundle)
    implements CarouselImageRepository {
  static const _directory = 'assets/images/carousel/';
  static final _photo = RegExp(r'\.(jpe?g|png|webp)$', caseSensitive: false);

  @override
  Future<List<String>> loadPaths() async {
    final assetManifest = await AssetManifest.loadFromAssetBundle(
      _assetBundle,
    );

    return assetManifest
        .listAssets()
        .where(
          (asset) => asset.startsWith(_directory) && _photo.hasMatch(asset),
        )
        .toList();
  }
}
