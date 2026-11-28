import 'package:gift_box_satisfactory/domain/repositories/haptics_repository.dart';
import 'package:vibration/vibration.dart';

final class VibrationHapticsRepository implements HapticsRepository {
  const VibrationHapticsRepository();

  @override
  Future<void> vibrate() => Vibration.vibrate(duration: 50);
}
