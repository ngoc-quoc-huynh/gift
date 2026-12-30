import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/audio_exception.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/just_audio_repository.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final player = MockAudioPlayer();
  final logger = MockLoggerRepository();
  final playback = JustAudioRepository(
    () => player,
    logger,
  ).createPlayback();

  setUpAll(() {
    registerFallbackValue(<AudioSource>[]);
    registerFallbackValue(const FormatException());
    registerFallbackValue(StackTrace.empty);
  });

  late StreamController<PlayerException> errors;

  setUp(() {
    errors = StreamController<PlayerException>.broadcast();
    when(() => player.errorStream).thenAnswer((_) => errors.stream);
  });

  tearDown(() async {
    reset(player);
    reset(logger);
    await errors.close();
  });

  test('createPlayback wraps a new player.', () {
    var created = 0;
    JustAudioRepository(() {
      created++;
      return player;
    }, logger).createPlayback();

    expect(created, 1);
  });

  test('load sets the asset.', () async {
    when(() => player.setAsset(any())).thenAnswer((_) => Future.value());

    await playback.load('assets/a.mp3');

    verify(() => player.setAsset('assets/a.mp3')).called(1);
  });

  test('play completes only when the audio has finished.', () async {
    final states = StreamController<ProcessingState>.broadcast();
    addTearDown(states.close);
    when(player.play).thenAnswer((_) => Future<void>.value());
    when(
      () => player.processingStateStream,
    ).thenAnswer((_) => states.stream);

    var finished = false;
    final playing = playback.play().then((_) => finished = true);
    await pumpEventQueue();
    states.add(ProcessingState.ready);
    await pumpEventQueue();
    expect(finished, isFalse);

    states.add(ProcessingState.completed);
    await playing;
    expect(finished, isTrue);
  });

  test('load throws AudioPlaybackException when loading fails.', () async {
    when(
      () => player.setAsset(any()),
    ).thenThrow(PlayerException(0, 'broken', 0));

    await expectLater(
      playback.load('assets/a.mp3'),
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

  test('load throws AudioPlaybackException without logging when '
      'interrupted.', () async {
    when(
      () => player.setAsset(any()),
    ).thenThrow(PlayerInterruptedException('Loading interrupted'));

    await expectLater(
      playback.load('assets/a.mp3'),
      throwsA(isA<AudioPlaybackException>()),
    );
    verifyNever(
      () => logger.logError(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    );
  });

  test('play throws AudioPlaybackException when playback fails.', () async {
    final states = StreamController<ProcessingState>.broadcast();
    addTearDown(states.close);
    when(player.play).thenAnswer((_) => Completer<void>().future);
    when(
      () => player.processingStateStream,
    ).thenAnswer((_) => states.stream);

    final playing = playback.play();
    await pumpEventQueue();
    errors.add(PlayerException(0, 'broken', 0));

    await expectLater(playing, throwsA(isA<AudioPlaybackException>()));
    verify(
      () => logger.logError(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).called(1);
  });

  test('play completes without logging when the player is disposed.', () async {
    final states = StreamController<ProcessingState>.broadcast();
    addTearDown(states.close);
    when(player.play).thenAnswer((_) => Completer<void>().future);
    when(
      () => player.processingStateStream,
    ).thenAnswer((_) => states.stream);

    final playing = playback.play();
    await pumpEventQueue();
    await errors.close();

    await expectLater(playing, completes);
    verifyNever(
      () => logger.logError(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    );
  });

  test('play throws AudioPlaybackException when playing fails.', () async {
    when(player.play).thenThrow(PlayerException(0, 'broken', 0));

    await expectLater(
      playback.play(),
      throwsA(isA<AudioPlaybackException>()),
    );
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
    expect(
      sources.map((source) => (source as UriAudioSource).uri.path),
      ['/assets/a.mp3', '/assets/b.mp3'],
    );
    verify(() => player.setLoopMode(.all)).called(1);
    verify(player.play).called(1);
  });

  test(
    'pause stops the player, so a phone call cannot start it again.',
    () async {
      when(player.stop).thenAnswer((_) => Future<void>.value());

      await playback.pause();

      verify(player.stop).called(1);
    },
  );

  test('resume plays the player.', () async {
    when(player.play).thenAnswer((_) => Future<void>.value());

    await playback.resume();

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

  test('playLoop throws AudioPlaybackException without logging or playing '
      'when interrupted.', () async {
    when(
      () => player.setLoopMode(.all),
    ).thenAnswer((_) => Future<void>.value());
    when(
      () => player.setAudioSources(any()),
    ).thenAnswer(
      (_) async => throw PlayerInterruptedException('Loading interrupted'),
    );

    await expectLater(
      playback.playLoop(['assets/a.mp3']),
      throwsA(isA<AudioPlaybackException>()),
    );
    verifyNever(player.play);
    verifyNever(
      () => logger.logError(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    );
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
