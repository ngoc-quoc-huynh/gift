import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/nfc_exception.dart';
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

  When<Future<bool>> whenSelect() =>
      when(() => nfcRepository.sendCommand(const SelectAidCommand(aid)));

  When<Future<bool>> whenVerify() =>
      when(() => nfcRepository.sendCommand(const VerifyPinCommand(password)));

  Future<bool> connect() => useCase(aid: aid, password: password);

  test('returns true when select and verify succeed.', () async {
    whenSelect().thenAnswer((_) async => true);
    whenVerify().thenAnswer((_) async => true);

    expect(await connect(), isTrue);
  });

  test('returns false without verifying when select fails.', () async {
    whenSelect().thenAnswer((_) async => false);

    expect(await connect(), isFalse);
    verifyNever(
      () => nfcRepository.sendCommand(const VerifyPinCommand(password)),
    );
  });

  test('returns false when verify fails.', () async {
    whenSelect().thenAnswer((_) async => true);
    whenVerify().thenAnswer((_) async => false);

    expect(await connect(), isFalse);
  });

  test('rethrows a lost connection during select.', () async {
    whenSelect().thenThrow(const NfcConnectionException());

    await expectLater(connect(), throwsA(const NfcConnectionException()));
  });

  test('rethrows a lost connection during verify.', () async {
    whenSelect().thenAnswer((_) async => true);
    whenVerify().thenThrow(const NfcConnectionException());

    await expectLater(connect(), throwsA(const NfcConnectionException()));
  });
}
