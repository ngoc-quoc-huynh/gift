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

  tearDown(() {
    reset(keyRepository);
    reset(imageRepository);
  });

  When<Future<GiftKeyMeta>> whenUpdateKey() =>
      when(() => keyRepository.updateKey(key));

  When<Future<void>> whenSaveImage() =>
      when(() => imageRepository.saveImage('image.webp', id: 1));

  Future<GiftKeyMetaWithImage> update() => useCase(
    id: key.id,
    imagePath: 'image.webp',
    name: key.name,
    birthday: key.birthday,
    aid: key.aid,
    password: key.password,
  );

  test('updates the key, then saves the image.', () async {
    whenUpdateKey().thenAnswer((_) async => meta);
    whenSaveImage().thenAnswer((_) => Future<void>.value());
    final image = MemoryFileSystem().file('1.webp');
    when(() => imageRepository.imageFile(1)).thenReturn(image);

    expect(await update(), GiftKeyMetaWithImage(meta: meta, image: image));
    verifyInOrder([
      () => keyRepository.updateKey(key),
      () => imageRepository.saveImage('image.webp', id: 1),
    ]);
  });

  // The edit page reloads the key on leaving, so it shows the saved row.
  test(
    'keeps the saved key and rethrows when saving the image fails.',
    () async {
      whenUpdateKey().thenAnswer((_) async => meta);
      whenSaveImage().thenThrow(const ImageStorageException());

      await expectLater(update(), throwsA(const ImageStorageException()));
      verifyNever(() => keyRepository.deleteKey(any()));
    },
  );

  test('keeps the picked image when updating the key fails.', () async {
    whenUpdateKey().thenThrow(const KeyStorageException());

    await expectLater(update(), throwsA(const KeyStorageException()));
    verifyNever(
      () => imageRepository.saveImage(any(), id: any(named: 'id')),
    );
  });
}
