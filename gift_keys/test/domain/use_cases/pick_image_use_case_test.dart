import 'package:file/file.dart';
import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/image_exception.dart';
import 'package:gift_keys/domain/use_cases/pick_image_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  const minSide = 800;
  final imageRepository = MockImageRepository();
  final useCase = PickImageUseCase(imageRepository);
  final fileSystem = MemoryFileSystem();
  final picked = fileSystem.file('picked.png');

  setUp(() {
    when(
      () => imageRepository.deleteTempImage(any()),
    ).thenAnswer((_) => Future<void>.value());
    when(
      () => imageRepository.deleteCompressedImage(any()),
    ).thenAnswer((_) => Future<void>.value());
  });

  tearDown(() => reset(imageRepository));

  When<Future<File?>> whenPick() => when(imageRepository.pickImageFromGallery);

  When<Future<File>> whenCompress() => when(
    () => imageRepository.compressImage(picked.path, minSide: minSide),
  );

  test('returns the compressed image.', () async {
    final compressed = fileSystem.file('compressed.webp');
    whenPick().thenAnswer((_) async => picked);
    whenCompress().thenAnswer((_) async => compressed);

    expect(await useCase(minSide: minSide), compressed);
    verify(() => imageRepository.deleteTempImage(picked.path)).called(1);
    verifyNever(() => imageRepository.deleteCompressedImage(any()));
  });

  // ignore: missing-test-assertion, verify is sufficient.
  test('deletes only the image it replaces.', () async {
    final earlier = fileSystem.file('earlier.webp');
    whenPick().thenAnswer((_) async => picked);
    whenCompress().thenAnswer((_) async => fileSystem.file('compressed.webp'));

    await useCase(minSide: minSide, replacing: earlier);

    verify(() => imageRepository.deleteCompressedImage(earlier.path)).called(1);
  });

  // ignore: missing-test-assertion, verify is sufficient.
  test('keeps the replaced image when nothing is picked.', () async {
    whenPick().thenAnswer((_) async => null);

    await useCase(minSide: minSide, replacing: fileSystem.file('earlier.webp'));

    verifyNever(() => imageRepository.deleteCompressedImage(any()));
  });

  test(
    'deletes the picked image and rethrows when compressing fails.',
    () async {
      whenPick().thenAnswer((_) async => picked);
      whenCompress().thenThrow(const ImagePickException());

      await expectLater(
        useCase(minSide: minSide),
        throwsA(const ImagePickException()),
      );
      verify(() => imageRepository.deleteTempImage(picked.path)).called(1);
      verifyNever(() => imageRepository.deleteCompressedImage(any()));
    },
  );

  test('rethrows when picking fails.', () async {
    whenPick().thenThrow(const ImagePickException());

    await expectLater(
      useCase(minSide: minSide),
      throwsA(const ImagePickException()),
    );
  });

  test('returns null when no image is picked.', () async {
    whenPick().thenAnswer((_) async => null);

    expect(await useCase(minSide: minSide), isNull);
  });
}
