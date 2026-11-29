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
    when(
      () => imageRepository.imageFile(any()),
    ).thenAnswer((invocation) {
      final id = invocation.positionalArguments.single as int;
      return fileSystem.file('$id.webp');
    });

    expect(
      useCase(),
      emits([
        GiftKeyMetaWithImage(meta: younger, image: fileSystem.file('2.webp')),
        GiftKeyMetaWithImage(meta: older, image: fileSystem.file('1.webp')),
      ]),
    );
  });
}
