import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/bundle_asset_repository.dart';

void main() {
  final repository = BundleAssetRepository(
    _FakeAssetBundle([
      'assets/audios/music_tape/a.mp3',
      'assets/audios/music_tape/b.webp',
      'assets/audios/ada/c.mp3',
      'assets/audios/music_tape_old/d.mp3',
    ]),
  );

  test('loadMusicTapePaths returns only music tape tracks.', () async {
    expect(await repository.loadMusicTapePaths(), [
      'assets/audios/music_tape/a.mp3',
    ]);
  });

  test('music tape tracks are bundled.', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final bundledRepository = BundleAssetRepository(rootBundle);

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
