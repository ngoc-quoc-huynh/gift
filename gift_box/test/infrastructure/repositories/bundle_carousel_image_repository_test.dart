import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/gift_box.dart';

void main() {
  test('loadPaths returns only the photos of the carousel folder.', () async {
    final repository = BundleCarouselImageRepository(
      _FakeAssetBundle([
        'assets/images/carousel/.DS_Store',
        'assets/images/carousel/IMG_1.JPG',
        'assets/images/carousel/a.webp',
        'assets/images/carousel/b.png',
        'assets/images/carousel/c.jpeg',
        'assets/images/carousel/webp.txt',
        'assets/images/carousel_old/d.webp',
        'assets/images/other/e.webp',
      ]),
    );

    expect(await repository.loadPaths(), [
      'assets/images/carousel/IMG_1.JPG',
      'assets/images/carousel/a.webp',
      'assets/images/carousel/b.png',
      'assets/images/carousel/c.jpeg',
    ]);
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
