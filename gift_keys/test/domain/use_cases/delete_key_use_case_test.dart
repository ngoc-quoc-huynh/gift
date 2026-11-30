import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/image_exception.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/use_cases/delete_key_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final keyRepository = MockKeyRepository();
  final imageRepository = MockImageRepository();
  final useCase = DeleteKeyUseCase(keyRepository, imageRepository);

  tearDown(() {
    reset(keyRepository);
    reset(imageRepository);
  });

  When<Future<void>> whenDeleteKey() => when(() => keyRepository.deleteKey(1));

  When<Future<void>> whenDeleteImage() =>
      when(() => imageRepository.deleteImage(1));

  test('deletes the key and its image.', () async {
    whenDeleteKey().thenAnswer((_) => Future<void>.value());
    whenDeleteImage().thenAnswer((_) => Future<void>.value());

    await expectLater(useCase(1), completes);
    verify(() => keyRepository.deleteKey(1)).called(1);
    verify(() => imageRepository.deleteImage(1)).called(1);
  });

  test('keeps the image when deleting the key fails.', () async {
    whenDeleteKey().thenThrow(const KeyStorageException());

    await expectLater(useCase(1), throwsA(const KeyStorageException()));
    verifyNever(() => imageRepository.deleteImage(1));
  });

  test('completes when only deleting the image fails.', () async {
    whenDeleteKey().thenAnswer((_) => Future<void>.value());
    whenDeleteImage().thenThrow(const ImageStorageException());

    await expectLater(useCase(1), completes);
    verify(() => imageRepository.deleteImage(1)).called(1);
  });
}
