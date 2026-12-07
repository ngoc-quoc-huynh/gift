part of 'ada_audio_bloc.dart';

@immutable
sealed class AdaAudioEvent {
  const AdaAudioEvent();
}

/// Unlock and main audio share one handler, so a new event stops the last.
sealed class AdaAudioPlaybackEvent extends AdaAudioEvent {
  const AdaAudioPlaybackEvent();
}

final class AdaAudioPlayUnlockEvent extends AdaAudioPlaybackEvent {
  const AdaAudioPlayUnlockEvent(this.id);

  final String id;
}

final class AdaAudioPlayMainEvent extends AdaAudioPlaybackEvent {
  const AdaAudioPlayMainEvent();
}

final class AdaAudioUpdateTranscript extends AdaAudioEvent {
  const AdaAudioUpdateTranscript(this.segment);

  final int segment;
}
