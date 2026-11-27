import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/use_cases/load_image_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final imageRepository = MockImageRepository();
  final useCase = LoadImageUseCase(imageRepository);

  test('returns the image of the key.', () {
    final file = MemoryFileSystem().file('1.webp');
    when(() => imageRepository.loadImage(1)).thenReturn(file);

    expect(useCase(1), file);
  });
}
