import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/bundle_asset_repository.dart';

void main() {
  final repository = BundleAssetRepository(
    _FakeAssetBundle([
      'assets/images/carousel/a.webp',
      'assets/images/carousel/b.png',
      'assets/images/other/c.webp',
      'assets/images/carousel_old/d.webp',
      'assets/audios/music_tape/a.mp3',
      'assets/audios/music_tape/b.webp',
      'assets/audios/ada/c.mp3',
      'assets/audios/music_tape_old/d.mp3',
    ]),
  );

  test('loadCarouselImagePaths returns only carousel images.', () async {
    expect(await repository.loadCarouselImagePaths(), [
      'assets/images/carousel/a.webp',
    ]);
  });

  test('loadMusicTapePaths returns only music tape tracks.', () async {
    expect(await repository.loadMusicTapePaths(), [
      'assets/audios/music_tape/a.mp3',
    ]);
  });

  test('carousel images and music tape tracks are bundled.', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final bundledRepository = BundleAssetRepository(rootBundle);

    expect(await bundledRepository.loadCarouselImagePaths(), isNotEmpty);
    expect(await bundledRepository.loadMusicTapePaths(), isNotEmpty);
  });
}

final class _FakeAssetBundle(final List<String> _assets)
    extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      const StandardMessageCodec().encodeMessage({
        for (final asset in _assets) asset: const <Object>[],
      })!;
}
