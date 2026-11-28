import 'package:bloc_test/bloc_test.dart';
import 'package:gift_box_satisfactory/ui/blocs/images_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final loadCarouselImages = MockLoadCarouselImagesUseCase();

  blocTest<ImagesCubit, ImagesState>(
    'load emits the image paths.',
    setUp: () =>
        when(loadCarouselImages.call).thenAnswer((_) async => ['b', 'a']),
    build: () => ImagesCubit(loadCarouselImages),
    act: (cubit) => cubit.load(),
    expect: () => const [
      ImagesLoadOnSuccess(['b', 'a']),
    ],
  );
}
