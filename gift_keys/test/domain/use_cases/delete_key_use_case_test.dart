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

  test('deletes the key and its image.', () async {
    when(
      () => keyRepository.deleteKey(1),
    ).thenAnswer((_) => Future<void>.value());
    when(
      () => imageRepository.deleteImage(1),
    ).thenAnswer((_) => Future<void>.value());

    await expectLater(useCase(1), completes);

    verify(() => keyRepository.deleteKey(1)).called(1);
    verify(() => imageRepository.deleteImage(1)).called(1);
  });

  test('keeps the image when deleting the key fails.', () async {
    when(
      () => keyRepository.deleteKey(2),
    ).thenAnswer((_) => Future.error(const KeyStorageException()));

    await expectLater(useCase(2), throwsA(const KeyStorageException()));

    verifyNever(() => imageRepository.deleteImage(2));
  });

  test('rethrows when deleting the image fails.', () async {
    when(
      () => keyRepository.deleteKey(3),
    ).thenAnswer((_) => Future<void>.value());
    when(
      () => imageRepository.deleteImage(3),
    ).thenAnswer((_) => Future.error(const ImageStorageException()));

    await expectLater(useCase(3), throwsA(const ImageStorageException()));

    verify(() => keyRepository.deleteKey(3)).called(1);
  });
}
