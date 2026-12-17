import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/ui/blocs/image_carousel/image_carousel_cubit.dart';

void main() {
  test(
    'initial state is 0.',
    () => expect(ImageCarouselCubit(imageDuration: .zero).state, 0),
  );

  group('init', () {
    blocTest<ImageCarouselCubit, int>(
      'emits nothing before the image duration has passed.',
      build: () =>
          ImageCarouselCubit(imageDuration: const Duration(seconds: 1)),
      act: (cubit) => cubit.init(),
      expect: () => const <int>[],
    );

    blocTest<ImageCarouselCubit, int>(
      'counts forward after each image duration.',
      build: () => ImageCarouselCubit(
        imageDuration: const Duration(milliseconds: 200),
      ),
      act: (cubit) => cubit.init(),
      wait: const Duration(milliseconds: 700),
      expect: () => const [1, 2, 3],
    );

    blocTest<ImageCarouselCubit, int>(
      'counts on from the current index.',
      build: () =>
          ImageCarouselCubit(imageDuration: const Duration(seconds: 1)),
      seed: () => 5,
      act: (cubit) => cubit.init(),
      wait: const Duration(seconds: 1),
      expect: () => const [6],
    );
  });
}
