import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/gift_key_with_image.dart';
import 'package:gift_keys/domain/use_cases/load_key_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final keyRepository = MockKeyRepository();
  final imageRepository = MockImageRepository();
  final useCase = LoadKeyUseCase(keyRepository, imageRepository);

  tearDown(() {
    reset(keyRepository);
    reset(imageRepository);
  });

  test('returns the key with its image.', () async {
    final giftKey = GiftKey(
      id: 1,
      name: 'Name',
      birthday: DateTime(2025),
      aid: 'F000000001',
      password: '1234',
    );
    final image = MemoryFileSystem().file('1.webp');
    when(() => keyRepository.loadKey(1)).thenAnswer((_) async => giftKey);
    when(() => imageRepository.imageFile(1)).thenReturn(image);

    expect(
      await useCase(1),
      GiftKeyWithImage(giftKey: giftKey, image: image),
    );
  });

  test('rethrows when the key is missing.', () async {
    when(
      () => keyRepository.loadKey(1),
    ).thenThrow(const KeyNotFoundException());

    await expectLater(useCase(1), throwsA(const KeyNotFoundException()));
  });
}
