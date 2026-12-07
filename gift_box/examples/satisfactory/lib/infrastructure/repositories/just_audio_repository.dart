import 'dart:async';

import 'package:gift_box/gift_box.dart';
import 'package:gift_box_satisfactory/domain/exceptions/audio_exception.dart';
import 'package:gift_box_satisfactory/domain/repositories/audio_repository.dart';
import 'package:just_audio/just_audio.dart';

final class const JustAudioRepository(
  final AudioPlayer Function() _createPlayer,
  final LoggerRepository _loggerRepository,
) implements AudioRepository {
  @override
  AudioPlayback createPlayback() =>
      JustAudioPlayback(_createPlayer(), _loggerRepository);
}

final class const JustAudioPlayback(
  final AudioPlayer _player,
  final LoggerRepository _loggerRepository,
) implements AudioPlayback {
  @override
  Stream<Duration> get positions => _player.positionStream;

  @override
  Future<void> load(String path) async {
    try {
      await _player.setAsset(path);
    } on PlayerException catch (e, stackTrace) {
      _fail('Failed to load audio: $path', e, stackTrace);
    }
  }

  @override
  Future<void> play() async {
    try {
      await _player.play();
      await _player.processingStateStream.any(
        (state) => state == ProcessingState.completed,
      );
    } on PlayerException catch (e, stackTrace) {
      _fail('Failed to play audio.', e, stackTrace);
    }
  }

  @override
  Future<void> playLoop(List<String> paths) async {
    try {
      await Future.wait([
        _player.setLoopMode(.all),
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
    _loggerRepository.logError(
      message,
      error: e,
      stackTrace: stackTrace,
    );
    Error.throwWithStackTrace(const AudioPlaybackException(), stackTrace);
  }
}
