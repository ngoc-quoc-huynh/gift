import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/image_exception.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/domain/use_cases/update_key_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final keyRepository = MockKeyRepository();
  final imageRepository = MockImageRepository();
  final useCase = UpdateKeyUseCase(keyRepository, imageRepository);
  final key = GiftKey(
    id: 1,
    name: 'Name',
    birthday: DateTime(2025),
    aid: 'F000000001',
    password: '1234',
  );
  final meta = GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime(2025));

  Future<GiftKeyMetaWithImage> update() => useCase(
    id: key.id,
    imagePath: 'image.webp',
    name: key.name,
    birthday: key.birthday,
    aid: key.aid,
    password: key.password,
  );

  tearDown(() {
    reset(keyRepository);
    reset(imageRepository);
  });

  test('saves the image, then updates the key.', () async {
    when(
      () => imageRepository.saveImage('image.webp', id: 1),
    ).thenAnswer((_) => Future<void>.value());
    when(() => keyRepository.updateKey(key)).thenAnswer((_) async => meta);
    final image = MemoryFileSystem().file('1.webp');
    when(() => imageRepository.imageFile(1)).thenReturn(image);

    expect(await update(), GiftKeyMetaWithImage(meta: meta, image: image));
    verifyInOrder([
      () => imageRepository.saveImage('image.webp', id: 1),
      () => keyRepository.updateKey(key),
    ]);
  });

  test('keeps the key when saving the image fails.', () async {
    when(
      () => imageRepository.saveImage('image.webp', id: 1),
    ).thenAnswer((_) => Future.error(const ImageStorageException()));
    when(() => keyRepository.updateKey(key)).thenAnswer((_) async => meta);

    await expectLater(update(), throwsA(const ImageStorageException()));
    verifyZeroInteractions(keyRepository);
  });

  test('rethrows when updating the key fails.', () async {
    when(
      () => imageRepository.saveImage('image.webp', id: 1),
    ).thenAnswer((_) => Future<void>.value());
    when(
      () => keyRepository.updateKey(key),
    ).thenAnswer((_) => Future.error(const KeyStorageException()));

    await expectLater(update(), throwsA(const KeyStorageException()));
  });
}
