import 'package:bloc_test/bloc_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/asset_exception.dart';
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

  blocTest<ImagesCubit, ImagesState>(
    'load emits ImagesLoadOnFailure when the images cannot be loaded.',
    setUp: () => when(
      loadCarouselImages.call,
    ).thenThrow(const AssetLoadException()),
    build: () => ImagesCubit(loadCarouselImages),
    act: (cubit) => cubit.load(),
    expect: () => const [ImagesLoadOnFailure()],
  );
}
