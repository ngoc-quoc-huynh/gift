import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/image_exception.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/use_cases/reset_keys_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final keyRepository = MockKeyRepository();
  final imageRepository = MockImageRepository();
  final useCase = ResetKeysUseCase(keyRepository, imageRepository);

  tearDown(() {
    reset(keyRepository);
    reset(imageRepository);
  });

  test('deletes all keys, then all images.', () async {
    when(keyRepository.deleteAllKeys).thenAnswer((_) => Future<void>.value());
    when(
      imageRepository.deleteAllImages,
    ).thenAnswer((_) => Future<void>.value());

    await expectLater(useCase(), completes);

    verifyInOrder([
      keyRepository.deleteAllKeys,
      imageRepository.deleteAllImages,
    ]);
  });

  test('keeps the images when deleting the keys fails.', () async {
    when(
      keyRepository.deleteAllKeys,
    ).thenAnswer((_) => Future.error(const KeyStorageException()));
    when(
      imageRepository.deleteAllImages,
    ).thenAnswer((_) => Future<void>.value());

    await expectLater(useCase(), throwsA(const KeyStorageException()));

    verifyNever(imageRepository.deleteAllImages);
  });

  test('completes when only deleting the images fails.', () async {
    when(keyRepository.deleteAllKeys).thenAnswer((_) => Future<void>.value());
    when(
      imageRepository.deleteAllImages,
    ).thenThrow(const ImageStorageException());

    await expectLater(useCase(), completes);
    verify(imageRepository.deleteAllImages).called(1);
  });
}
