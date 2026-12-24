import 'dart:math';

import 'package:gift_box/src/domain/exceptions/carousel_image_exception.dart';
import 'package:gift_box/src/domain/repositories/carousel_image_repository.dart';

/// Randomizes the order of the photos for a carousel.
class const LoadCarouselImagesUseCase(
  final CarouselImageRepository _carouselImageRepository,
  final Random _random,
) {
  /// Returns shuffled asset paths without decoding the images.
  ///
  /// Throws [CarouselImageException] if the paths cannot be loaded.
  Future<List<String>> call() async =>
      (await _carouselImageRepository.loadPaths())..shuffle(_random);
}
