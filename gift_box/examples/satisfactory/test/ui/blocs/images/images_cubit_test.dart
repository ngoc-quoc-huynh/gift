import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/ui/blocs/images/images_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final loadCarouselImages = MockLoadCarouselImagesUseCase();

  tearDown(() => reset(loadCarouselImages));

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

  test('load emits nothing when the cubit is closed meanwhile.', () async {
    final paths = Completer<List<String>>();
    when(loadCarouselImages.call).thenAnswer((_) => paths.future);
    final cubit = ImagesCubit(loadCarouselImages);
    final states = <ImagesState>[];
    cubit.stream.listen(states.add);

    final load = cubit.load();
    await cubit.close();
    paths.complete(['a']);
    await load;

    expect(states, isEmpty);
  });
}
