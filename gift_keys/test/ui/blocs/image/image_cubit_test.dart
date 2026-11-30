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
  When<Future<File?>> whenPick({File? replacing}) =>
      when(() => pickImage(minSide: 800, replacing: replacing));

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
      'emits ImagePickInProgress, then ImagePickOnSuccess.',
      setUp: () => whenPick().thenAnswer((_) async => file),
      build: build,
      act: (cubit) => cubit.pick(minSide: 800),
      expect: () => [const ImagePickInProgress(), ImagePickOnSuccess(file)],
    );

    blocTest<ImageCubit, ImageState>(
      'emits ImagePickInProgress, then ImageInitial when nothing is picked.',
      setUp: () => whenPick().thenAnswer((_) async => null),
      build: build,
      act: (cubit) => cubit.pick(minSide: 800),
      expect: () => const [ImagePickInProgress(), ImageInitial()],
    );

    blocTest<ImageCubit, ImageState>(
      'emits ImagePickOnFailure when picking fails.',
      setUp: () => whenPick().thenThrow(const ImagePickException()),
      build: build,
      act: (cubit) => cubit.pick(minSide: 800),
      expect: () => const [ImagePickInProgress(), ImagePickOnFailure()],
    );

    blocTest<ImageCubit, ImageState>(
      'emits ImagePickOnFailure and rethrows errors that are not '
      'AppExceptions.',
      setUp: () => whenPick().thenThrow(StateError('bug')),
      build: build,
      act: (cubit) => cubit.pick(minSide: 800),
      expect: () => const [ImagePickInProgress(), ImagePickOnFailure()],
      errors: () => [isA<StateError>()],
    );

    blocTest<ImageCubit, ImageState>(
      'emits nothing and picks nothing while a pick is in progress.',
      setUp: () => whenPick().thenAnswer((_) async => file),
      build: build,
      seed: () => const ImagePickInProgress(),
      act: (cubit) => cubit.pick(minSide: 800),
      expect: () => const <ImageState>[],
      verify: (_) => verifyNever(
        () => pickImage(minSide: 800, replacing: any(named: 'replacing')),
      ),
    );

    test('emits nothing when the result arrives after close.', () async {
      final picked = Completer<File?>();
      whenPick().thenAnswer((_) => picked.future);
      final cubit = build();

      final pick = cubit.pick(minSide: 800);
      await cubit.close();
      picked.complete(file);

      await pick;
      expect(cubit.state, const ImagePickInProgress());
    });

    test('emits nothing when the failure arrives after close.', () async {
      final picked = Completer<File?>();
      whenPick().thenAnswer((_) => picked.future);
      final cubit = build();

      final pick = cubit.pick(minSide: 800);
      await cubit.close();
      picked.completeError(const ImagePickException());

      await pick;
      expect(cubit.state, const ImagePickInProgress());
    });

    test('replaces its earlier pick.', () async {
      final next = MemoryFileSystem().file('2.webp');
      whenPick().thenAnswer((_) async => file);
      whenPick(replacing: file).thenAnswer((_) async => next);
      final cubit = build();

      await cubit.pick(minSide: 800);
      await cubit.pick(minSide: 800);

      expect(cubit.state, ImagePickOnSuccess(next));
      await cubit.close();
    });

    // ignore: missing-test-assertion, verify is sufficient.
    test('discards its pick on close.', () async {
      whenPick().thenAnswer((_) async => file);
      final cubit = build();

      await cubit.pick(minSide: 800);
      await cubit.close();

      verify(() => discardPickedImage(file)).called(1);
    });

    // ignore: missing-test-assertion, verify is sufficient.
    test('discards a pick that arrives after close.', () async {
      final picked = Completer<File?>();
      whenPick().thenAnswer((_) => picked.future);
      final cubit = build();

      final pick = cubit.pick(minSide: 800);
      await cubit.close();
      picked.complete(file);
      await pick;

      verify(() => discardPickedImage(file)).called(1);
    });

    // ignore: missing-test-assertion, verify is sufficient.
    test('discards a pick that completes while close discards.', () async {
      final next = MemoryFileSystem().file('2.webp');
      final picked = Completer<File?>();
      final discarded = Completer<void>();
      whenPick().thenAnswer((_) async => file);
      whenPick(replacing: file).thenAnswer((_) => picked.future);
      when(() => discardPickedImage(file)).thenAnswer((_) => discarded.future);
      final cubit = build();

      await cubit.pick(minSide: 800);
      final pick = cubit.pick(minSide: 800);
      final close = cubit.close();
      await Future<void>.delayed(Duration.zero);
      picked.complete(next);
      await pick;
      discarded.complete();
      await close;

      verify(() => discardPickedImage(file)).called(1);
      verify(() => discardPickedImage(next)).called(1);
    });
  });
}
