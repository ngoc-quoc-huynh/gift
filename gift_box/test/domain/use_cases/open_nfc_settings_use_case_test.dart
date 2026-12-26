import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/domain.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('opens the NFC settings.', () async {
    final nfcRepository = MockNfcRepository();
    when(nfcRepository.openSettings).thenAnswer((_) => Future<void>.value());

    await OpenNfcSettingsUseCase(nfcRepository).call();

    verify(nfcRepository.openSettings).called(1);
  });
}
