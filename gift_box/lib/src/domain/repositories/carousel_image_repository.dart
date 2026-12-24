import 'package:gift_box/src/domain/exceptions/carousel_image_exception.dart';

/// Provides the asset paths of the carousel images.
abstract interface class CarouselImageRepository {
  /// Returns a mutable list of asset paths that the caller can shuffle.
  ///
  /// Returns an empty list if there are no photos. Throws
  /// [CarouselImageException] if the paths cannot be loaded.
  Future<List<String>> loadPaths();
}
