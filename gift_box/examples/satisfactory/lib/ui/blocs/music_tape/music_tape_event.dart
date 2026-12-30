part of 'music_tape_bloc.dart';

@immutable
sealed class const MusicTapeEvent();

final class const MusicTapeInitializeEvent() extends MusicTapeEvent;

/// These run one after another, so the last one wins.
sealed class const MusicTapePlaybackEvent() extends MusicTapeEvent;

final class const MusicTapePlayEvent() extends MusicTapePlaybackEvent;

final class const MusicTapeStopEvent() extends MusicTapePlaybackEvent;

/// Pauses the music, but the tape stays on.
final class const MusicTapePauseEvent() extends MusicTapePlaybackEvent;

final class const MusicTapeResumeEvent() extends MusicTapePlaybackEvent;

final class const MusicTapeDuckVolumeEvent({required final bool isDucked})
    extends MusicTapeEvent;
