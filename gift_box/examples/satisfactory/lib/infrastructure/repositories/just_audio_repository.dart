import 'dart:async';

import 'package:gift_box/gift_box.dart';
import 'package:gift_box_satisfactory/domain/exceptions/audio_exception.dart';
import 'package:gift_box_satisfactory/domain/repositories/audio_repository.dart';
import 'package:just_audio/just_audio.dart';

final class JustAudioRepository implements AudioRepository {
  const JustAudioRepository(this._createPlayer, this._loggerRepository);

  final AudioPlayer Function() _createPlayer;
  final LoggerRepository _loggerRepository;

  @override
  AudioPlayback createPlayback() =>
      JustAudioPlayback(_createPlayer(), _loggerRepository);
}

final class JustAudioPlayback implements AudioPlayback {
  const JustAudioPlayback(this._player, this._loggerRepository);

  final AudioPlayer _player;
  final LoggerRepository _loggerRepository;

  @override
  Stream<Duration> get positions => _player.positionStream;

  @override
  Future<void> play(String path) async {
    try {
      await _player.setAsset(path);
      await _player.play();
      await _player.processingStateStream.any(
        (state) => state == ProcessingState.completed,
      );
    } on PlayerException catch (e, stackTrace) {
      _fail('Failed to play audio: $path', e, stackTrace);
    }
  }

  @override
  Future<void> playLoop(List<String> paths) async {
    try {
      await Future.wait([
        _player.setLoopMode(LoopMode.all),
        _player.setAudioSources(
          paths.map(AudioSource.asset).toList(growable: false),
        ),
      ]);
    } on PlayerException catch (e, stackTrace) {
      _fail('Failed to load the music tape.', e, stackTrace);
    }
    unawaited(_player.play());
  }

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  Future<void> dispose() => _player.dispose();

  Never _fail(String message, Exception e, StackTrace stackTrace) {
    _loggerRepository.logException(
      message,
      exception: e,
      stackTrace: stackTrace,
    );
    Error.throwWithStackTrace(const AudioPlaybackException(), stackTrace);
  }
}
