import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/key_meta.dart';
import 'package:gift_keys/domain/use_cases/load_key_metas_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final keyRepository = MockKeyRepository();
  final useCase = LoadKeyMetasUseCase(keyRepository);

  test('returns sorted key metas.', () async {
    final older = GiftKeyMeta(id: 1, name: 'A', birthday: DateTime(2024));
    final younger = GiftKeyMeta(id: 2, name: 'B', birthday: DateTime(2025));
    when(keyRepository.loadKeyMetas).thenAnswer((_) async => [older, younger]);

    expect(await useCase(), [younger, older]);
  });
}
