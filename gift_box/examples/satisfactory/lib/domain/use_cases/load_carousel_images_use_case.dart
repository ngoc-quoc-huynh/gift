import 'dart:math';

import 'package:gift_box_satisfactory/domain/repositories/asset_repository.dart';

/// Loads the carousel images in a random order.
class LoadCarouselImagesUseCase {
  const LoadCarouselImagesUseCase(this._assetRepository, this._random);

  final AssetRepository _assetRepository;
  final Random _random;

  Future<List<String>> call() async =>
      (await _assetRepository.loadImagePaths())..shuffle(_random);
}
