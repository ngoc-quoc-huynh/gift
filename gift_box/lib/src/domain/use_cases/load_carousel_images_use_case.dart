import 'dart:math';

import 'package:gift_box/src/domain/repositories/carousel_image_repository.dart';

/// Loads the carousel images in a random order.
class const LoadCarouselImagesUseCase(
  final CarouselImageRepository _carouselImageRepository,
  final Random _random,
) {
  Future<List<String>> call() async =>
      (await _carouselImageRepository.loadPaths())..shuffle(_random);
}
