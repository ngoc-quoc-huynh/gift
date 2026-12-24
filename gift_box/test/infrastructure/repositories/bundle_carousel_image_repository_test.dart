import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/gift_box.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  for (final (problem, data, error) in [
    ('missing', null, isA<FlutterError>()),
    ('corrupt', ByteData(1)..setUint8(0, 255), isA<FormatException>()),
  ]) {
    testWidgets('logs and translates a $problem manifest.', (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMessageHandler(
        'flutter/assets',
        (_) async => data,
      );
      final logger = MockLoggerRepository();
      final repository = BundleCarouselImageRepository(
        PlatformAssetBundle(),
        logger,
      );

      await expectLater(
        repository.loadPaths(),
        throwsA(isA<CarouselImageException>()),
      );
      verify(
        () => logger.logError(
          any(),
          error: any(named: 'error', that: error),
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
    });
  }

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
      MockLoggerRepository(),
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
