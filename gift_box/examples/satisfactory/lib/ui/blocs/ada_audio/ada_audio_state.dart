part of 'ada_audio_bloc.dart';

@immutable
sealed class AdaAudioState extends Equatable {
  const AdaAudioState();

  @override
  List<Object?> get props => [];
}

final class AdaAudioIdle extends AdaAudioState {
  const AdaAudioIdle();
}

final class AdaAudioPlaying extends AdaAudioState {
  const AdaAudioPlaying(this.id, this.segment);

  final ShopItemId id;

  /// The index of the current transcript segment.
  final int segment;

  @override
  List<Object?> get props => [id, segment];
}
