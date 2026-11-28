import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/use_cases/reset_keys_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final keyRepository = MockKeyRepository();
  final imageRepository = MockImageRepository();
  final useCase = ResetKeysUseCase(keyRepository, imageRepository);

  test('deletes all keys and images.', () async {
    when(keyRepository.deleteAllKeys).thenAnswer((_) => Future<void>.value());
    when(
      imageRepository.deleteAllImages,
    ).thenAnswer((_) => Future<void>.value());

    await expectLater(useCase(), completes);

    verify(keyRepository.deleteAllKeys).called(1);
    verify(imageRepository.deleteAllImages).called(1);
  });

  test('rethrows the original exception.', () async {
    reset(keyRepository);
    when(
      keyRepository.deleteAllKeys,
    ).thenAnswer((_) => Future.error(const KeyStorageException()));
    when(
      imageRepository.deleteAllImages,
    ).thenAnswer((_) => Future<void>.value());

    await expectLater(useCase(), throwsA(const KeyStorageException()));
  });
}
