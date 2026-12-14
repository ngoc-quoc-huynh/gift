part of 'ada_audio_bloc.dart';

sealed class const AdaAudioState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const AdaAudioIdle() extends AdaAudioState;

final class const AdaAudioPlaying(
  final ShopItem item,

  /// The index of the current transcript segment.
  final int segment,
) extends AdaAudioState {
  @override
  List<Object?> get props => [item, segment];
}
