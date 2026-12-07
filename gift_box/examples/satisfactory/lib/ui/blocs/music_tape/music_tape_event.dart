part of 'music_tape_bloc.dart';

@immutable
sealed class const MusicTapeEvent();

final class const MusicTapeInitializeEvent() extends MusicTapeEvent;

final class const MusicTapePlayEvent() extends MusicTapeEvent;

final class const MusicTapeStopEvent() extends MusicTapeEvent;

final class const MusicTapeDuckVolumeEvent({required final bool isDucked})
    extends MusicTapeEvent;
