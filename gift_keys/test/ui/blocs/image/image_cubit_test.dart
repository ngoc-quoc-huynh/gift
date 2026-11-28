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
  final loadImage = MockLoadImageUseCase();
  final pickImage = MockPickImageUseCase();
  final file = MemoryFileSystem().file('1.webp');

  ImageCubit build() => ImageCubit(loadImage, pickImage);

  tearDown(() {
    reset(loadImage);
    reset(pickImage);
  });

  test('initial state is null.', () => expect(build().state, isNull));

  blocTest<ImageCubit, File?>(
    'load emits the stored image.',
    setUp: () => when(() => loadImage(1)).thenReturn(file),
    build: build,
    act: (cubit) => cubit.load(1),
    expect: () => [file],
  );

  group('pick', () {
    blocTest<ImageCubit, File?>(
      'emits the picked image.',
      setUp: () =>
          when(() => pickImage(minWidth: 800)).thenAnswer((_) async => file),
      build: build,
      act: (cubit) => cubit.pick(minWidth: 800),
      expect: () => [file],
    );

    blocTest<ImageCubit, File?>(
      'keeps the image when nothing is picked.',
      setUp: () =>
          when(() => pickImage(minWidth: 800)).thenAnswer((_) async => null),
      build: build,
      seed: () => file,
      act: (cubit) => cubit.pick(minWidth: 800),
      expect: () => const <File?>[],
    );

    blocTest<ImageCubit, File?>(
      'keeps the image when picking fails.',
      setUp: () => when(
        () => pickImage(minWidth: 800),
      ).thenThrow(const ImagePickException()),
      build: build,
      seed: () => file,
      act: (cubit) => cubit.pick(minWidth: 800),
      expect: () => const <File?>[],
    );

    test('ignores the picked image after close.', () async {
      final picked = Completer<File?>();
      when(() => pickImage(minWidth: 800)).thenAnswer((_) => picked.future);
      final cubit = build();

      final pick = cubit.pick(minWidth: 800);
      await cubit.close();
      picked.complete(file);

      await expectLater(pick, completes);
      expect(cubit.state, isNull);
    });
  });
}
