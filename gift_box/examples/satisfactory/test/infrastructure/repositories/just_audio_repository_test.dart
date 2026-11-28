import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/just_audio_repository.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final player = MockAudioPlayer();
  final playback = JustAudioPlayback(player);

  setUpAll(() => registerFallbackValue(<AudioSource>[]));

  tearDown(() => reset(player));

  test('createPlayback wraps a new player.', () {
    var created = 0;
    JustAudioRepository(() {
      created++;
      return player;
    }).createPlayback();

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

  test('playLoop loops all tracks.', () async {
    when(
      () => player.setLoopMode(LoopMode.all),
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
    verify(() => player.setLoopMode(LoopMode.all)).called(1);
    verify(player.play).called(1);
  });

  test('setVolume and dispose forward to the player.', () async {
    when(() => player.setVolume(any())).thenAnswer((_) => Future<void>.value());
    when(player.dispose).thenAnswer((_) => Future<void>.value());

    await playback.setVolume(0.5);
    await playback.dispose();

    verify(() => player.setVolume(0.5)).called(1);
    verify(player.dispose).called(1);
  });
}
