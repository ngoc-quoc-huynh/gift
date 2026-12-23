import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/domain.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('returns the paths shuffled with the given random.', () async {
    final carouselImageRepository = MockCarouselImageRepository();
    const paths = ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'];
    when(carouselImageRepository.loadPaths).thenAnswer((_) async => [...paths]);

    final result = await LoadCarouselImagesUseCase(
      carouselImageRepository,
      Random(1),
    ).call();

    expect(result, [...paths]..shuffle(Random(1)));
    expect(result, isNot(paths));
  });
}
