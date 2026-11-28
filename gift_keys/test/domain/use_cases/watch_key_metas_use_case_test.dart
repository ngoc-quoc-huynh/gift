import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/domain/use_cases/watch_key_metas_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final keyRepository = MockKeyRepository();
  final useCase = WatchKeyMetasUseCase(keyRepository);

  test('emits sorted key metas.', () {
    final older = GiftKeyMeta(id: 1, name: 'A', birthday: DateTime(2024));
    final younger = GiftKeyMeta(id: 2, name: 'B', birthday: DateTime(2025));
    when(
      keyRepository.watchKeyMetas,
    ).thenAnswer((_) => Stream.value([older, younger]));

    expect(useCase(), emits([younger, older]));
  });
}
