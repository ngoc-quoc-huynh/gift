import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_carousel_images_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('returns the paths shuffled with the given random.', () async {
    final assetRepository = MockAssetRepository();
    const paths = ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'];
    when(assetRepository.loadCarouselImagePaths)
        .thenAnswer((_) async => [...paths]);

    final result = await LoadCarouselImagesUseCase(
      assetRepository,
      Random(1),
    ).call();

    expect(result, [...paths]..shuffle(Random(1)));
    expect(result, isNot(paths));
  });
}
