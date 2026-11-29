import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/app_exception.dart';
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

  tearDown(() {
    reset(keyRepository);
    reset(imageRepository);
  });

  test('saves the key and moves its image.', () async {
    final meta = GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime(2025));
    when(
      () => keyRepository.saveKey(
        name: 'Name',
        birthday: DateTime(2025),
        aid: 'F000000001',
        password: '1234',
      ),
    ).thenAnswer((_) async => meta);
    when(
      () => imageRepository.saveImage('image.webp', id: 1),
    ).thenAnswer((_) => Future<void>.value());
    final image = MemoryFileSystem().file('1.webp');
    when(() => imageRepository.imageFile(1)).thenReturn(image);

    final result = await useCase(
      imagePath: 'image.webp',
      name: 'Name',
      birthday: DateTime(2025),
      aid: 'F000000001',
      password: '1234',
    );

    expect(result, GiftKeyMetaWithImage(meta: meta, image: image));
    verify(() => imageRepository.saveImage('image.webp', id: 1)).called(1);
  });

  test('deletes the key and rethrows if moving its image fails.', () async {
    final meta = GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime(2025));
    when(
      () => keyRepository.saveKey(
        name: 'Name',
        birthday: DateTime(2025),
        aid: 'F000000001',
        password: '1234',
      ),
    ).thenAnswer((_) async => meta);
    when(
      () => imageRepository.saveImage('image.webp', id: 1),
    ).thenThrow(const ImageStorageException());
    when(
      () => keyRepository.deleteKey(1),
    ).thenAnswer((_) => Future<void>.value());

    await expectLater(
      useCase(
        imagePath: 'image.webp',
        name: 'Name',
        birthday: DateTime(2025),
        aid: 'F000000001',
        password: '1234',
      ),
      throwsA(const ImageStorageException()),
    );
    verify(() => keyRepository.deleteKey(1)).called(1);
  });

  test('rethrows without moving the image if saving the key fails.', () async {
    when(
      () => keyRepository.saveKey(
        name: 'Name',
        birthday: DateTime(2025),
        aid: 'F000000001',
        password: '1234',
      ),
    ).thenThrow(const KeyStorageException());

    await expectLater(
      useCase(
        imagePath: 'image.webp',
        name: 'Name',
        birthday: DateTime(2025),
        aid: 'F000000001',
        password: '1234',
      ),
      throwsA(const KeyStorageException()),
    );
    verifyNever(() => imageRepository.saveImage(any(), id: any(named: 'id')));
    verifyNever(() => keyRepository.deleteKey(any()));
  });

  test('throws if removing the key after a failed move fails.', () async {
    when(
      () => keyRepository.saveKey(
        name: 'Name',
        birthday: DateTime(2025),
        aid: 'F000000001',
        password: '1234',
      ),
    ).thenAnswer(
      (_) async => GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime(2025)),
    );
    when(
      () => imageRepository.saveImage('image.webp', id: 1),
    ).thenThrow(const ImageStorageException());
    when(
      () => keyRepository.deleteKey(1),
    ).thenThrow(const KeyStorageException());

    await expectLater(
      useCase(
        imagePath: 'image.webp',
        name: 'Name',
        birthday: DateTime(2025),
        aid: 'F000000001',
        password: '1234',
      ),
      throwsA(isA<AppException>()),
    );
  });
}
