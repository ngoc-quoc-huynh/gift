import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/use_cases/mark_gift_opened_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('marks the gift opened.', () async {
    final giftRepository = MockGiftRepository();
    when(giftRepository.markOpened).thenAnswer((_) => Future<void>.value());

    await MarkGiftOpenedUseCase(giftRepository).call();

    verify(giftRepository.markOpened).called(1);
  });
}
