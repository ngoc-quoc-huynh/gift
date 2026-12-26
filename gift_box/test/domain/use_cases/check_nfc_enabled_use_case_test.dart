import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/domain.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('returns whether NFC is enabled.', () async {
    final nfcRepository = MockNfcRepository();
    when(nfcRepository.isEnabled).thenAnswer((_) async => true);

    expect(await CheckNfcEnabledUseCase(nfcRepository).call(), isTrue);
  });
}
