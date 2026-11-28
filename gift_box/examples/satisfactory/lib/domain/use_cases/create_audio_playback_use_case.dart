import 'package:gift_box_satisfactory/domain/repositories/audio_repository.dart';

class CreateAudioPlaybackUseCase {
  const CreateAudioPlaybackUseCase(this._audioRepository);

  final AudioRepository _audioRepository;

  AudioPlayback call() => _audioRepository.createPlayback();
}
