import 'dart:math';

import 'package:gift_box_satisfactory/domain/repositories/asset_repository.dart';

/// Loads the music tape tracks in a random order.
class LoadMusicTapeUseCase {
  const LoadMusicTapeUseCase(this._assetRepository, this._random);

  final AssetRepository _assetRepository;
  final Random _random;

  Future<List<String>> call() async =>
      (await _assetRepository.loadMusicTapePaths())..shuffle(_random);
}
