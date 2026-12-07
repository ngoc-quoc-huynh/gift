import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/audio_exception.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/just_audio_repository.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final player = MockAudioPlayer();
  final logger = MockLoggerRepository();
  final playback = JustAudioPlayback(player, logger);

  setUpAll(() {
    registerFallbackValue(<AudioSource>[]);
    registerFallbackValue(const FormatException());
    registerFallbackValue(StackTrace.empty);
  });

  tearDown(() {
    reset(player);
    reset(logger);
  });

  test('createPlayback wraps a new player.', () {
    var created = 0;
    JustAudioRepository(() {
      created++;
      return player;
    }, logger).createPlayback();

    expect(created, 1);
  });

  test('play completes when the audio has finished.', () async {
    when(() => player.setAsset(any())).thenAnswer((_) => Future.value());
    when(player.play).thenAnswer((_) => Future<void>.value());
    when(() => player.processingStateStream).thenAnswer(
      (_) => Stream.fromIterable([
        ProcessingState.ready,
        ProcessingState.completed,
      ]),
    );

    await playback.play('assets/a.mp3');

    verifyInOrder([() => player.setAsset('assets/a.mp3'), player.play]);
  });

  test('play throws AudioPlaybackException when loading fails.', () async {
    when(
      () => player.setAsset(any()),
    ).thenThrow(PlayerException(0, 'broken', 0));

    await expectLater(
      playback.play('assets/a.mp3'),
      throwsA(isA<AudioPlaybackException>()),
    );
    verify(
      () => logger.logError(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).called(1);
  });

  test('playLoop loops all tracks.', () async {
    when(
      () => player.setLoopMode(.all),
    ).thenAnswer((_) => Future<void>.value());
    when(
      () => player.setAudioSources(any()),
    ).thenAnswer((_) => Future.value());
    when(player.play).thenAnswer((_) => Future<void>.value());

    await playback.playLoop(['assets/a.mp3', 'assets/b.mp3']);

    final sources =
        verify(() => player.setAudioSources(captureAny())).captured.single
            as List<AudioSource>;
    expect(sources, hasLength(2));
    verify(() => player.setLoopMode(.all)).called(1);
    verify(player.play).called(1);
  });

  test('playLoop throws AudioPlaybackException and does not play when '
      'loading fails.', () async {
    when(
      () => player.setLoopMode(.all),
    ).thenAnswer((_) => Future<void>.value());
    when(
      () => player.setAudioSources(any()),
    ).thenAnswer((_) async => throw PlayerException(0, 'broken', 0));

    await expectLater(
      playback.playLoop(['assets/a.mp3']),
      throwsA(isA<AudioPlaybackException>()),
    );
    verifyNever(player.play);
    verify(
      () => logger.logError(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).called(1);
  });

  test('setVolume forwards to the player.', () async {
    when(() => player.setVolume(any())).thenAnswer((_) => Future<void>.value());

    await playback.setVolume(0.5);

    verify(() => player.setVolume(0.5)).called(1);
  });

  test('dispose forwards to the player.', () async {
    when(player.dispose).thenAnswer((_) => Future<void>.value());

    await playback.dispose();

    verify(player.dispose).called(1);
  });
}
