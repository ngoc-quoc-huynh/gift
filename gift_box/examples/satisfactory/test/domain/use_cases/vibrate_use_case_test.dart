import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/use_cases/vibrate_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('vibrates.', () async {
    final hapticsRepository = MockHapticsRepository();
    when(hapticsRepository.vibrate).thenAnswer((_) => Future<void>.value());

    await VibrateUseCase(hapticsRepository).call();

    verify(hapticsRepository.vibrate).called(1);
  });
}
