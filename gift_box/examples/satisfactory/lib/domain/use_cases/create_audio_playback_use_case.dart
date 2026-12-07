import 'package:gift_box_satisfactory/domain/repositories/audio_repository.dart';

class const CreateAudioPlaybackUseCase(final AudioRepository _audioRepository) {
  AudioPlayback call() => _audioRepository.createPlayback();
}
