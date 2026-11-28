import 'dart:async';

import 'package:gift_box_satisfactory/domain/repositories/audio_repository.dart';
import 'package:just_audio/just_audio.dart';

final class JustAudioRepository implements AudioRepository {
  const JustAudioRepository(this._createPlayer);

  final AudioPlayer Function() _createPlayer;

  @override
  AudioPlayback createPlayback() => JustAudioPlayback(_createPlayer());
}

final class JustAudioPlayback implements AudioPlayback {
  const JustAudioPlayback(this._player);

  final AudioPlayer _player;

  @override
  Stream<Duration> get positions => _player.positionStream;

  @override
  Future<void> play(String path) async {
    await _player.setAsset(path);
    await _player.play();
    await _player.processingStateStream.any(
      (state) => state == ProcessingState.completed,
    );
  }

  @override
  Future<void> playLoop(List<String> paths) async {
    await Future.wait([
      _player.setLoopMode(LoopMode.all),
      _player.setAudioSources(
        paths.map(AudioSource.asset).toList(growable: false),
      ),
    ]);
    unawaited(_player.play());
  }

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  Future<void> dispose() => _player.dispose();
}
