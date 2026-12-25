import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/haptics_exception.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/vibration_haptics_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vibration_platform_interface/vibration_platform_interface.dart';

import '../../mocks.dart';

void main() {
  final platform = MockVibrationPlatform();
  final loggerRepository = MockLoggerRepository();
  final repository = VibrationHapticsRepository(loggerRepository);

  setUpAll(() {
    final previous = VibrationPlatform.instance;
    VibrationPlatform.instance = platform;
    addTearDown(() => VibrationPlatform.instance = previous);
  });

  tearDown(() {
    reset(platform);
    reset(loggerRepository);
  });

  Future<void> vibrateCall() => platform.vibrate(
    duration: 50,
    pattern: any(named: 'pattern'),
    repeat: any(named: 'repeat'),
    intensities: any(named: 'intensities'),
    amplitude: any(named: 'amplitude'),
    sharpness: any(named: 'sharpness'),
  );

  group('vibrate', () {
    test('vibrates for 50 milliseconds.', () async {
      when(vibrateCall).thenAnswer((_) => Future<void>.value());

      await repository.vibrate();

      verify(vibrateCall).called(1);
      verifyNever(
        () => loggerRepository.logError(
          any(),
          error: any(named: 'error'),
          stackTrace: any(named: 'stackTrace'),
        ),
      );
    });

    test('throws HapticsException and logs when the platform fails.', () async {
      final exception = PlatformException(code: 'error');
      when(vibrateCall).thenThrow(exception);

      await expectLater(
        repository.vibrate(),
        throwsA(const HapticsException()),
      );
      verify(
        () => loggerRepository.logError(
          any(),
          error: exception,
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
    });
  });
}
