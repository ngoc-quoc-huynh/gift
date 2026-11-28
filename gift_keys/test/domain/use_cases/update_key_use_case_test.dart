import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/domain/use_cases/update_key_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final keyRepository = MockKeyRepository();
  final imageRepository = MockImageRepository();
  final useCase = UpdateKeyUseCase(keyRepository, imageRepository);

  test('updates the key and moves its image.', () async {
    final meta = GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime(2025));
    when(
      () => keyRepository.updateKey(
        GiftKey(
          id: 1,
          name: 'Name',
          birthday: DateTime(2025),
          aid: 'F000000001',
          password: '1234',
        ),
      ),
    ).thenAnswer((_) async => meta);
    when(
      () => imageRepository.saveImage('image.webp', id: 1),
    ).thenAnswer((_) => Future<void>.value());

    final result = await useCase(
      id: 1,
      imagePath: 'image.webp',
      name: 'Name',
      birthday: DateTime(2025),
      aid: 'F000000001',
      password: '1234',
    );

    expect(result, meta);
    verify(() => imageRepository.saveImage('image.webp', id: 1)).called(1);
  });

  test('rethrows the original exception.', () async {
    when(
      () => imageRepository.saveImage('image.webp', id: 2),
    ).thenAnswer((_) => Future<void>.value());
    when(
      () => keyRepository.updateKey(
        GiftKey(
          id: 2,
          name: 'Name',
          birthday: DateTime(2025),
          aid: 'F000000001',
          password: '1234',
        ),
      ),
    ).thenAnswer((_) => Future.error(const KeyStorageException()));

    await expectLater(
      useCase(
        id: 2,
        imagePath: 'image.webp',
        name: 'Name',
        birthday: DateTime(2025),
        aid: 'F000000001',
        password: '1234',
      ),
      throwsA(const KeyStorageException()),
    );
  });
}
