import 'package:gift_box_satisfactory/domain/repositories/haptics_repository.dart';

class VibrateUseCase {
  const VibrateUseCase(this._hapticsRepository);

  final HapticsRepository _hapticsRepository;

  Future<void> call() => _hapticsRepository.vibrate();
}
