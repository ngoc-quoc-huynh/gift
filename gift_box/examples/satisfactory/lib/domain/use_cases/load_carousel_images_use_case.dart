import 'dart:math';

import 'package:gift_box_satisfactory/domain/repositories/asset_repository.dart';

/// Loads the carousel images in a random order.
class const LoadCarouselImagesUseCase(
  final AssetRepository _assetRepository,
  final Random _random,
) {
  Future<List<String>> call() async =>
      (await _assetRepository.loadCarouselImagePaths())..shuffle(_random);
}
