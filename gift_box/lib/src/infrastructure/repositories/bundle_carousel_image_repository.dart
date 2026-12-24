import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:gift_box/src/domain/exceptions/carousel_image_exception.dart';
import 'package:gift_box/src/domain/repositories/carousel_image_repository.dart';
import 'package:gift_box/src/domain/repositories/logger_repository.dart';

/// JPEG, PNG, and WebP photos bundled under `assets/images/carousel/` in the app.
final class const BundleCarouselImageRepository(
  final AssetBundle _assetBundle,
  final LoggerRepository _logger,
) implements CarouselImageRepository {
  static const _directory = 'assets/images/carousel/';
  static final _photo = RegExp(r'\.(jpe?g|png|webp)$', caseSensitive: false);

  @override
  Future<List<String>> loadPaths() async {
    final AssetManifest manifest;
    try {
      manifest = await AssetManifest.loadFromAssetBundle(_assetBundle);
    } on Object catch (error, stackTrace) {
      // Flutter reports a missing asset as a FlutterError.
      if (error is! Exception && error is! FlutterError) {
        rethrow;
      }
      _logger.logError(
        'Failed to load carousel photos.',
        error: error,
        stackTrace: stackTrace,
      );
      Error.throwWithStackTrace(const CarouselImageException(), stackTrace);
    }

    return manifest
        .listAssets()
        .where(
          (asset) => asset.startsWith(_directory) && _photo.hasMatch(asset),
        )
        .toList();
  }
}
