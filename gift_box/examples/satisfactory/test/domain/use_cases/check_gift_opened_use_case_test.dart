import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/use_cases/check_gift_opened_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('returns whether the gift is opened.', () {
    final giftRepository = MockGiftRepository();
    when(giftRepository.isOpened).thenAnswer((_) async => true);

    expect(CheckGiftOpenedUseCase(giftRepository).call(), completion(isTrue));
  });
}
