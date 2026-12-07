import 'package:gift_box_satisfactory/domain/repositories/haptics_repository.dart';

class const VibrateUseCase(final HapticsRepository _hapticsRepository) {
  Future<void> call() => _hapticsRepository.vibrate();
}
