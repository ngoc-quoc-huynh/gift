import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/domain/use_cases/watch_key_metas_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final keyRepository = MockKeyRepository();
  final imageRepository = MockImageRepository();
  final useCase = WatchKeyMetasUseCase(keyRepository, imageRepository);

  test('emits sorted key metas with their images.', () {
    final fileSystem = MemoryFileSystem();
    final older = GiftKeyMeta(id: 1, name: 'A', birthday: DateTime(2024));
    final younger = GiftKeyMeta(id: 2, name: 'B', birthday: DateTime(2025));
    when(
      keyRepository.watchKeyMetas,
    ).thenAnswer((_) => Stream.value([older, younger]));
    final olderImage = fileSystem.file('1.webp');
    final youngerImage = fileSystem.file('2.webp');
    when(() => imageRepository.imageFile(1)).thenReturn(olderImage);
    when(() => imageRepository.imageFile(2)).thenReturn(youngerImage);

    expect(
      useCase(),
      emits([
        GiftKeyMetaWithImage(meta: younger, image: youngerImage),
        GiftKeyMetaWithImage(meta: older, image: olderImage),
      ]),
    );
  });
}
