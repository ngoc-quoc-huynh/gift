import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/use_cases/load_key_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final keyRepository = MockKeyRepository();
  final useCase = LoadKeyUseCase(keyRepository);

  test('returns the key.', () async {
    final giftKey = GiftKey(
      id: 1,
      name: 'Name',
      birthday: DateTime(2025),
      aid: 'F000000001',
      password: '1234',
    );
    when(() => keyRepository.loadKey(1)).thenAnswer((_) async => giftKey);

    expect(await useCase(1), giftKey);
  });
}
