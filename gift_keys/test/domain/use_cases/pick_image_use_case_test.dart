import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/use_cases/pick_image_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final imageRepository = MockImageRepository();
  final useCase = PickImageUseCase(imageRepository);
  final fileSystem = MemoryFileSystem();

  tearDown(() => reset(imageRepository));

  test('returns the compressed image.', () async {
    final picked = fileSystem.file('picked.png');
    final compressed = fileSystem.file('compressed.webp');
    when(imageRepository.pickImageFromGallery).thenAnswer((_) async => picked);
    when(
      () => imageRepository.compressImage(picked.path, minWidth: 800),
    ).thenAnswer((_) async => compressed);

    expect(await useCase(minWidth: 800), compressed);
  });

  test('returns null when no image is picked.', () async {
    when(imageRepository.pickImageFromGallery).thenAnswer((_) async => null);

    expect(await useCase(minWidth: 800), isNull);
    verifyNever(
      () => imageRepository.compressImage(
        any(),
        minWidth: any(named: 'minWidth'),
      ),
    );
  });
}
