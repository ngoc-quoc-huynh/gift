import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:file/file.dart';
import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/image_exception.dart';
import 'package:gift_keys/ui/blocs/image/image_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final pickImage = MockPickImageUseCase();
  final discardPickedImage = MockDiscardPickedImageUseCase();
  final file = MemoryFileSystem().file('1.webp');

  ImageCubit build() => ImageCubit(pickImage, discardPickedImage);

  setUpAll(() => registerFallbackValue(file));

  setUp(
    () => when(
      () => discardPickedImage(any()),
    ).thenAnswer((_) => Future<void>.value()),
  );

  tearDown(() {
    reset(pickImage);
    reset(discardPickedImage);
  });

  test(
    'initial state is ImageInitial.',
    () => expect(build().state, const ImageInitial()),
  );

  group('pick', () {
    blocTest<ImageCubit, ImageState>(
      'emits the picked image.',
      setUp: () =>
          when(() => pickImage(minWidth: 800)).thenAnswer((_) async => file),
      build: build,
      act: (cubit) => cubit.pick(minWidth: 800),
      expect: () => [const ImagePickInProgress(), ImagePickOnSuccess(file)],
    );

    blocTest<ImageCubit, ImageState>(
      'returns to initial when nothing is picked.',
      setUp: () =>
          when(() => pickImage(minWidth: 800)).thenAnswer((_) async => null),
      build: build,
      act: (cubit) => cubit.pick(minWidth: 800),
      expect: () => const [ImagePickInProgress(), ImageInitial()],
    );

    blocTest<ImageCubit, ImageState>(
      'emits a failure when picking fails.',
      setUp: () => when(
        () => pickImage(minWidth: 800),
      ).thenThrow(const ImagePickException()),
      build: build,
      act: (cubit) => cubit.pick(minWidth: 800),
      expect: () => const [ImagePickInProgress(), ImagePickOnFailure()],
    );

    blocTest<ImageCubit, ImageState>(
      'emits a failure and rethrows errors that are not AppExceptions.',
      setUp: () =>
          when(() => pickImage(minWidth: 800)).thenThrow(StateError('bug')),
      build: build,
      act: (cubit) => cubit.pick(minWidth: 800),
      expect: () => const [ImagePickInProgress(), ImagePickOnFailure()],
      errors: () => [isA<StateError>()],
    );

    blocTest<ImageCubit, ImageState>(
      'ignores a pick while one is in progress.',
      setUp: () =>
          when(() => pickImage(minWidth: 800)).thenAnswer((_) async => file),
      build: build,
      seed: () => const ImagePickInProgress(),
      act: (cubit) => cubit.pick(minWidth: 800),
      expect: () => const <ImageState>[],
      verify: (_) => verifyNever(
        () => pickImage(minWidth: 800, replacing: any(named: 'replacing')),
      ),
    );

    test('ignores the picked image after close.', () async {
      final picked = Completer<File?>();
      when(() => pickImage(minWidth: 800)).thenAnswer((_) => picked.future);
      final cubit = build();

      final pick = cubit.pick(minWidth: 800);
      await cubit.close();
      picked.complete(file);

      await expectLater(pick, completes);
      expect(cubit.state, const ImagePickInProgress());
    });

    test('ignores a failure after close.', () async {
      final picked = Completer<File?>();
      when(() => pickImage(minWidth: 800)).thenAnswer((_) => picked.future);
      final cubit = build();

      final pick = cubit.pick(minWidth: 800);
      await cubit.close();
      picked.completeError(const ImagePickException());

      await expectLater(pick, completes);
      expect(cubit.state, const ImagePickInProgress());
    });

    test('replaces its earlier pick.', () async {
      final next = MemoryFileSystem().file('2.webp');
      when(() => pickImage(minWidth: 800)).thenAnswer((_) async => file);
      when(
        () => pickImage(minWidth: 800, replacing: file),
      ).thenAnswer((_) async => next);
      final cubit = build();

      await cubit.pick(minWidth: 800);
      await cubit.pick(minWidth: 800);

      expect(cubit.state, ImagePickOnSuccess(next));
      await cubit.close();
    });

    test('discards its pick on close.', () async {
      when(() => pickImage(minWidth: 800)).thenAnswer((_) async => file);
      final cubit = build();

      await cubit.pick(minWidth: 800);
      await cubit.close();

      verify(() => discardPickedImage(file)).called(1);
    });

    test('discards a pick that arrives after close.', () async {
      final picked = Completer<File?>();
      when(() => pickImage(minWidth: 800)).thenAnswer((_) => picked.future);
      final cubit = build();

      final pick = cubit.pick(minWidth: 800);
      await cubit.close();
      picked.complete(file);
      await pick;

      verify(() => discardPickedImage(file)).called(1);
    });
  });
}
