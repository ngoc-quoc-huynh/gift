part of 'ada_audio_bloc.dart';

@immutable
sealed class const AdaAudioEvent();

/// Unlock and main audio share one handler, so a new event stops the last.
sealed class const AdaAudioPlaybackEvent() extends AdaAudioEvent;

final class const AdaAudioPlayUnlockEvent(final ShopItemId id)
    extends AdaAudioPlaybackEvent;

final class const AdaAudioPlayMainEvent() extends AdaAudioPlaybackEvent;

final class const AdaAudioUpdateTranscript(final int segment)
    extends AdaAudioEvent;
