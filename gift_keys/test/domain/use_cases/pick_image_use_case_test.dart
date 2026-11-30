import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/image_exception.dart';
import 'package:gift_keys/domain/use_cases/pick_image_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final imageRepository = MockImageRepository();
  final useCase = PickImageUseCase(imageRepository);
  final fileSystem = MemoryFileSystem();

  setUp(() {
    when(
      () => imageRepository.deleteTempImage(any()),
    ).thenAnswer((_) => Future<void>.value());
    when(
      () => imageRepository.deleteCompressedImage(any()),
    ).thenAnswer((_) => Future<void>.value());
  });

  tearDown(() => reset(imageRepository));

  test('returns the compressed image.', () async {
    final picked = fileSystem.file('picked.png');
    final compressed = fileSystem.file('compressed.webp');
    when(imageRepository.pickImageFromGallery).thenAnswer((_) async => picked);
    when(
      () => imageRepository.compressImage(picked.path, minWidth: 800),
    ).thenAnswer((_) async => compressed);

    expect(await useCase(minWidth: 800), compressed);
    verify(() => imageRepository.deleteTempImage(picked.path)).called(1);
    verifyNever(() => imageRepository.deleteCompressedImage(any()));
  });

  // ignore: missing-test-assertion, verify is sufficient.
  test('deletes only the image it replaces.', () async {
    final picked = fileSystem.file('picked.png');
    final earlier = fileSystem.file('earlier.webp');
    when(imageRepository.pickImageFromGallery).thenAnswer((_) async => picked);
    when(
      () => imageRepository.compressImage(picked.path, minWidth: 800),
    ).thenAnswer((_) async => fileSystem.file('compressed.webp'));

    await useCase(minWidth: 800, replacing: earlier);

    verify(() => imageRepository.deleteCompressedImage(earlier.path)).called(1);
  });

  // ignore: missing-test-assertion, verify is sufficient.
  test('keeps the replaced image when nothing is picked.', () async {
    when(imageRepository.pickImageFromGallery).thenAnswer((_) async => null);

    await useCase(minWidth: 800, replacing: fileSystem.file('earlier.webp'));

    verifyNever(() => imageRepository.deleteCompressedImage(any()));
  });

  test('deletes the picked image and rethrows if compressing fails.', () async {
    final picked = fileSystem.file('picked.png');
    when(imageRepository.pickImageFromGallery).thenAnswer((_) async => picked);
    when(
      () => imageRepository.compressImage(picked.path, minWidth: 800),
    ).thenThrow(const ImagePickException());

    await expectLater(
      useCase(minWidth: 800),
      throwsA(const ImagePickException()),
    );
    verify(() => imageRepository.deleteTempImage(picked.path)).called(1);
    verifyNever(() => imageRepository.deleteCompressedImage(any()));
  });

  test('rethrows if picking fails.', () async {
    when(
      imageRepository.pickImageFromGallery,
    ).thenThrow(const ImagePickException());

    await expectLater(
      useCase(minWidth: 800),
      throwsA(const ImagePickException()),
    );
    verifyNever(() => imageRepository.deleteTempImage(any()));
  });

  test('returns null when no image is picked.', () async {
    when(imageRepository.pickImageFromGallery).thenAnswer((_) async => null);

    expect(await useCase(minWidth: 800), isNull);
    verifyNever(() => imageRepository.deleteTempImage(any()));
    verifyNever(
      () => imageRepository.compressImage(
        any(),
        minWidth: any(named: 'minWidth'),
      ),
    );
  });
}
