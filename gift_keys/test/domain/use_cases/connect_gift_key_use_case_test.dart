import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/nfc_command.dart';
import 'package:gift_keys/domain/use_cases/connect_gift_key_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  const aid = 'F000000001';
  const password = '1234';
  final nfcRepository = MockNfcRepository();
  final useCase = ConnectGiftKeyUseCase(nfcRepository);

  tearDown(() => reset(nfcRepository));

  test('returns true when select and verify succeed.', () async {
    when(
      () => nfcRepository.sendCommand(const SelectAidCommand(aid)),
    ).thenAnswer((_) async => true);
    when(
      () => nfcRepository.sendCommand(const VerifyPinCommand(password)),
    ).thenAnswer((_) async => true);

    expect(await useCase(aid: aid, password: password), isTrue);
  });

  test('returns false without verifying when select fails.', () async {
    when(
      () => nfcRepository.sendCommand(const SelectAidCommand(aid)),
    ).thenAnswer((_) async => false);

    expect(await useCase(aid: aid, password: password), isFalse);
    verifyNever(
      () => nfcRepository.sendCommand(const VerifyPinCommand(password)),
    );
  });

  test('returns false when verify fails.', () async {
    when(
      () => nfcRepository.sendCommand(const SelectAidCommand(aid)),
    ).thenAnswer((_) async => true);
    when(
      () => nfcRepository.sendCommand(const VerifyPinCommand(password)),
    ).thenAnswer((_) async => false);

    expect(await useCase(aid: aid, password: password), isFalse);
  });
}
