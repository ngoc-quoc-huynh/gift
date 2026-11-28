import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/domain/use_cases/add_key_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final keyRepository = MockKeyRepository();
  final imageRepository = MockImageRepository();
  final useCase = AddKeyUseCase(keyRepository, imageRepository);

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
      () => imageRepository.moveImageToAppDir('image.webp', 1),
    ).thenAnswer((_) => Future<void>.value());

    final result = await useCase(
      imagePath: 'image.webp',
      name: 'Name',
      birthday: DateTime(2025),
      aid: 'F000000001',
      password: '1234',
    );

    expect(result, meta);
    verify(() => imageRepository.moveImageToAppDir('image.webp', 1)).called(1);
  });
}
