import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/src/ui/blocs/image_carousel/image_carousel_cubit.dart';

void main() {
  test(
    'initial state is 0.',
    () => expect(ImageCarouselCubit().state, 0),
  );

  group('init', () {
    blocTest<ImageCarouselCubit, int>(
      'emits nothing before the image duration has passed.',
      build: ImageCarouselCubit.new,
      act: (cubit) => cubit.init(const Duration(seconds: 1)),
      expect: () => const <int>[],
    );

    blocTest<ImageCarouselCubit, int>(
      'counts forward after each image duration.',
      build: ImageCarouselCubit.new,
      act: (cubit) => cubit.init(const Duration(milliseconds: 200)),
      wait: const Duration(milliseconds: 700),
      expect: () => const [1, 2, 3],
    );

    blocTest<ImageCarouselCubit, int>(
      'counts on from the current index.',
      build: ImageCarouselCubit.new,
      seed: () => 5,
      act: (cubit) => cubit.init(const Duration(seconds: 1)),
      wait: const Duration(seconds: 1),
      expect: () => const [6],
    );
  });
}
