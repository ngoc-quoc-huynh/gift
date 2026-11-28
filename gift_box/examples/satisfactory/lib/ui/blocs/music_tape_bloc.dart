import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:gift_box_satisfactory/domain/repositories/audio_repository.dart';
import 'package:gift_box_satisfactory/domain/use_cases/create_audio_playback_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_music_tape_use_case.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

part 'music_tape_event.dart';

class MusicTapeBloc extends HydratedBloc<MusicTapeEvent, bool> {
  MusicTapeBloc(this._loadMusicTape, this._createAudioPlayback) : super(false) {
    on<MusicTapeInitializeEvent>(
      _onMusicTapeInitializeEvent,
      transformer: droppable(),
    );
    on<MusicTapePlayEvent>(
      _onMusicTapePlayEvent,
      transformer: droppable(),
    );
    on<MusicTapeStopEvent>(
      _onMusicTapeStopEvent,
      transformer: droppable(),
    );
    on<MusicTapeDuckVolumeEvent>(
      _onMusicTapeDuckVolumeEvent,
      transformer: droppable(),
    );
  }

  final LoadMusicTapeUseCase _loadMusicTape;
  final CreateAudioPlaybackUseCase _createAudioPlayback;
  static const _storageKey = 'music_tape';

  AudioPlayback? _playback;
  late final List<String> _assets;

  Future<void> _onMusicTapeInitializeEvent(
    MusicTapeInitializeEvent event,
    Emitter<bool> emit,
  ) async {
    _assets = await _loadMusicTape();
    if (state) {
      add(const MusicTapePlayEvent());
    }
  }

  Future<void> _onMusicTapePlayEvent(
    MusicTapePlayEvent event,
    Emitter<bool> emit,
  ) async {
    await _disposeAudioPlayer();
    final playback = _playback = _createAudioPlayback();
    await playback.playLoop(_assets);
    emit(true);
  }

  Future<void> _onMusicTapeStopEvent(
    MusicTapeStopEvent event,
    Emitter<bool> emit,
  ) async {
    await _disposeAudioPlayer();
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

  Future<void> _disposeAudioPlayer() async {
    await _playback?.dispose();
    _playback = null;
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
    await _disposeAudioPlayer();
    await super.close();
  }
}
