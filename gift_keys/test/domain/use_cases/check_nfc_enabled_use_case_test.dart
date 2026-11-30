import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/use_cases/check_nfc_enabled_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final nfcRepository = MockNfcRepository();
  final useCase = CheckNfcEnabledUseCase(nfcRepository);

  for (final (state, enabled) in [('on', true), ('off', false)]) {
    test('returns $enabled when NFC is $state.', () async {
      when(nfcRepository.isEnabled).thenAnswer((_) async => enabled);

      expect(await useCase(), enabled);
    });
  }
}
