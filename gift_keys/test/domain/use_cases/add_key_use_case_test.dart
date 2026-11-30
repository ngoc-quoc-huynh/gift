import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/image_exception.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/domain/use_cases/add_key_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final keyRepository = MockKeyRepository();
  final imageRepository = MockImageRepository();
  final useCase = AddKeyUseCase(keyRepository, imageRepository);
  final meta = GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime(2025));

  tearDown(() {
    reset(keyRepository);
    reset(imageRepository);
  });

  When<Future<GiftKeyMeta>> whenSaveKey() => when(
    () => keyRepository.saveKey(
      name: 'Name',
      birthday: DateTime(2025),
      aid: 'F000000001',
      password: '1234',
    ),
  );

  When<Future<void>> whenSaveImage() =>
      when(() => imageRepository.saveImage('image.webp', id: 1));

  Future<GiftKeyMetaWithImage> addKey() => useCase(
    imagePath: 'image.webp',
    name: 'Name',
    birthday: DateTime(2025),
    aid: 'F000000001',
    password: '1234',
  );

  test('saves the key and moves its image.', () async {
    whenSaveKey().thenAnswer((_) async => meta);
    whenSaveImage().thenAnswer((_) => Future<void>.value());
    final image = MemoryFileSystem().file('1.webp');
    when(() => imageRepository.imageFile(1)).thenReturn(image);

    expect(await addKey(), GiftKeyMetaWithImage(meta: meta, image: image));
    verify(() => imageRepository.saveImage('image.webp', id: 1)).called(1);
  });

  test('deletes the key and rethrows when moving its image fails.', () async {
    whenSaveKey().thenAnswer((_) async => meta);
    whenSaveImage().thenThrow(const ImageStorageException());
    when(
      () => keyRepository.deleteKey(1),
    ).thenAnswer((_) => Future<void>.value());

    await expectLater(addKey(), throwsA(const ImageStorageException()));
    verify(() => keyRepository.deleteKey(1)).called(1);
  });

  test('skips the image when saving the key fails.', () async {
    whenSaveKey().thenThrow(const KeyStorageException());

    await expectLater(addKey(), throwsA(const KeyStorageException()));
    verifyNever(
      () => imageRepository.saveImage(any(), id: any(named: 'id')),
    );
  });

  test('throws the delete error when removing the key fails.', () async {
    whenSaveKey().thenAnswer((_) async => meta);
    whenSaveImage().thenThrow(const ImageStorageException());
    when(() => keyRepository.deleteKey(1))
        .thenThrow(const KeyStorageException());

    await expectLater(addKey(), throwsA(const KeyStorageException()));
  });
}
