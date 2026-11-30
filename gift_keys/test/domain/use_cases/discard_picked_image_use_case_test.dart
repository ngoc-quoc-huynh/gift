import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/use_cases/discard_picked_image_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final imageRepository = MockImageRepository();
  final useCase = DiscardPickedImageUseCase(imageRepository);

  tearDown(() => reset(imageRepository));

  // ignore: missing-test-assertion, verify is sufficient.
  test('deletes the compressed image.', () async {
    final image = MemoryFileSystem().file('1.webp');
    when(
      () => imageRepository.deleteCompressedImage(image.path),
    ).thenAnswer((_) => Future<void>.value());

    await useCase(image);

    verify(() => imageRepository.deleteCompressedImage(image.path)).called(1);
  });
}
