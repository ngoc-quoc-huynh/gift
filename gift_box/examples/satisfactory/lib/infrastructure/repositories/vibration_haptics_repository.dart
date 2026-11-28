import 'package:flutter/services.dart';
import 'package:gift_box/gift_box.dart';
import 'package:gift_box_satisfactory/domain/exceptions/haptics_exception.dart';
import 'package:gift_box_satisfactory/domain/repositories/haptics_repository.dart';
import 'package:vibration/vibration.dart';

final class VibrationHapticsRepository implements HapticsRepository {
  const VibrationHapticsRepository(this._loggerRepository);

  final LoggerRepository _loggerRepository;

  @override
  Future<void> vibrate() async {
    try {
      await Vibration.vibrate(duration: 50);
    } on PlatformException catch (e, stackTrace) {
      _loggerRepository.logException(
        'Failed to vibrate.',
        exception: e,
        stackTrace: stackTrace,
      );
      Error.throwWithStackTrace(const HapticsException(), stackTrace);
    }
  }
}
