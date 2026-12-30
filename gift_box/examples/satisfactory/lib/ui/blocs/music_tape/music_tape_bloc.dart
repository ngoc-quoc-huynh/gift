import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/domain/repositories/audio_repository.dart';
import 'package:gift_box_satisfactory/domain/use_cases/create_audio_playback_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_music_tape_use_case.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

part 'music_tape_event.dart';

class MusicTapeBloc(
  final LoadMusicTapeUseCase _loadMusicTape,
  final CreateAudioPlaybackUseCase _createAudioPlayback,
) extends HydratedBloc<MusicTapeEvent, bool> {
  this : super(false) {
    on<MusicTapeInitializeEvent>(
      _onMusicTapeInitializeEvent,
      transformer: droppable(),
    );
    on<MusicTapePlaybackEvent>(
      (event, emit) => switch (event) {
        MusicTapePlayEvent() => _play(emit),
        MusicTapeStopEvent() => _stop(emit),
        MusicTapePauseEvent() => _playback?.pause(),
        MusicTapeResumeEvent() => unawaited(_playback?.resume()),
      },
      transformer: sequential(),
    );
    on<MusicTapeDuckVolumeEvent>(
      _onMusicTapeDuckVolumeEvent,
      transformer: droppable(),
    );
  }

  static const _storageKey = 'music_tape';

  AudioPlayback? _playback;

  void _onMusicTapeInitializeEvent(
    MusicTapeInitializeEvent event,
    Emitter<bool> emit,
  ) {
    if (state) {
      add(const MusicTapePlayEvent());
    }
  }

  Future<void> _play(Emitter<bool> emit) async {
    final assets = await _loadMusicTape();
    if (isClosed) {
      return;
    }
    await _disposePlayback();
    final playback = _playback = _createAudioPlayback();
    try {
      await playback.playLoop(assets);
      emit(true);
    } on AppException {
      // Only close() disposes a playback while it loads. Keep the saved state
      // then, so the tape resumes at the next start.
      if (_playback == null) {
        return;
      }
      await _disposePlayback();
      emit(false);
    }
  }

  Future<void> _stop(Emitter<bool> emit) async {
    await _disposePlayback();
    emit(false);
  }

  void _onMusicTapeDuckVolumeEvent(
    MusicTapeDuckVolumeEvent event,
    Emitter<bool> emit,
  ) {
    final volume = switch (event.isDucked) {
      true => 0.5,
      false => 1.0,
    };
    unawaited(_playback?.setVolume(volume));
  }

  Future<void> _disposePlayback() async {
    final playback = _playback;
    _playback = null;
    await playback?.dispose();
  }

  // A fixed prefix, because --obfuscate renames the runtime type between
  // builds.
  @override
  String get storagePrefix => _storageKey;

  @override
  bool fromJson(Map<String, dynamic> json) => json[_storageKey] as bool;

  @override
  Map<String, dynamic>? toJson(bool state) => {
    _storageKey: state,
  };

  @override
  Future<void> close() async {
    await _disposePlayback();
    await super.close();
  }
}
