import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/domain/use_cases/start_emulation_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('returns the emulation status stream.', () {
    final nfcRepository = MockNfcRepository();
    when(
      () => nfcRepository.startEmulation(aid: 'aid', pin: 'pin'),
    ).thenAnswer((_) => Stream.value(NfcStatus.success));

    expect(
      StartEmulationUseCase(nfcRepository).call(aid: 'aid', pin: 'pin'),
      emits(NfcStatus.success),
    );
  });
}
