import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:gift_box_satisfactory/domain/repositories/asset_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/audio_repository.dart';
import 'package:gift_box_satisfactory/domain/utils/extensions/list.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

part 'event.dart';

final class MusicTapeBloc extends HydratedBloc<MusicTapeEvent, bool> {
  MusicTapeBloc() : super(false) {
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

  static final _assetRepository = Injector.instance<AssetRepository>();
  static final _audioRepository = Injector.instance<AudioRepository>();
  static const _storageKey = 'music_tape';

  AudioPlayback? _playback;
  late final List<String> _assets;

  Future<void> _onMusicTapeInitializeEvent(
    MusicTapeInitializeEvent event,
    Emitter<bool> emit,
  ) async {
    _assets = await _assetRepository.loadMusicTapePaths();
    if (state) {
      add(const MusicTapePlayEvent());
    }
  }

  Future<void> _onMusicTapePlayEvent(
    MusicTapePlayEvent event,
    Emitter<bool> emit,
  ) async {
    await _disposeAudioPlayer();
    final playback = _playback = _audioRepository.createPlayback();
    await playback.playLoop([..._assets]..shuffleSeeded());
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
