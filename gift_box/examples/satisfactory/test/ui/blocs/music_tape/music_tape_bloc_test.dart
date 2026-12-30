import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/audio_exception.dart';
import 'package:gift_box_satisfactory/ui/blocs/music_tape/music_tape_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final loadMusicTape = MockLoadMusicTapeUseCase();
  final createAudioPlayback = MockCreateAudioPlaybackUseCase();
  final playback = MockAudioPlayback();
  final storage = MockStorage();
  const paths = ['b.mp3', 'a.mp3'];

  MusicTapeBloc build() => MusicTapeBloc(loadMusicTape, createAudioPlayback);

  setUpAll(() {
    when(
      // ignore: avoid-dynamic, since it is the method signature.
      () => storage.write(any(), any<dynamic>()),
    ).thenAnswer((_) => Future.value());
    HydratedBloc.storage = storage;
  });

  setUp(() {
    when(loadMusicTape.call).thenAnswer((_) async => paths);
    when(createAudioPlayback.call).thenReturn(playback);
    when(() => playback.playLoop(paths)).thenAnswer((_) => Future.value());
    when(playback.pause).thenAnswer((_) => Future.value());
    when(playback.resume).thenAnswer((_) => Future.value());
    when(playback.dispose).thenAnswer((_) => Future.value());
  });

  tearDown(() {
    reset(loadMusicTape);
    reset(createAudioPlayback);
    reset(playback);
  });

  tearDownAll(() => HydratedBloc.storage = null);

  blocTest<MusicTapeBloc, bool>(
    'play loops the loaded tracks.',
    build: build,
    act: (bloc) => bloc
      ..add(const MusicTapeInitializeEvent())
      ..add(const MusicTapePlayEvent()),
    wait: .zero,
    expect: () => const [true],
    verify: (_) => verify(() => playback.playLoop(paths)).called(1),
  );

  blocTest<MusicTapeBloc, bool>(
    'stop disposes the playback.',
    build: build,
    act: (bloc) async {
      bloc
        ..add(const MusicTapeInitializeEvent())
        ..add(const MusicTapePlayEvent());
      await Future<void>.delayed(.zero);
      bloc.add(const MusicTapeStopEvent());
      await Future<void>.delayed(.zero);
      // Closing the bloc also disposes the playback, so check before that.
      verify(playback.dispose).called(1);
    },
    expect: () => const [true, false],
  );

  blocTest<MusicTapeBloc, bool>(
    'play again disposes the previous playback.',
    build: build,
    act: (bloc) async {
      bloc
        ..add(const MusicTapePlayEvent())
        ..add(const MusicTapePlayEvent());
      await Future<void>.delayed(.zero);
      // Closing the bloc also disposes the playback, so check before that.
      verify(playback.dispose).called(1);
    },
    expect: () => const [true],
  );

  blocTest<MusicTapeBloc, bool>(
    'initialize resumes playing when the tape was on.',
    build: build,
    seed: () => true,
    act: (bloc) => bloc.add(const MusicTapeInitializeEvent()),
    wait: .zero,
    verify: (_) => verify(() => playback.playLoop(paths)).called(1),
  );

  test('close during the track load starts no playback.', () async {
    final tracks = Completer<List<String>>();
    when(loadMusicTape.call).thenAnswer((_) => tracks.future);
    final bloc = build()..add(const MusicTapePlayEvent());
    await Future<void>.delayed(.zero);

    final closing = bloc.close();
    tracks.complete(paths);
    await expectLater(closing, completes);

    verifyNever(createAudioPlayback.call);
  });

  blocTest<MusicTapeBloc, bool>(
    'each play loads a new track order.',
    setUp: () {
      final orders = [
        paths,
        paths.reversed.toList(),
      ];
      when(loadMusicTape.call).thenAnswer((_) async => orders.removeAt(0));
      when(() => playback.playLoop(any())).thenAnswer((_) => Future.value());
    },
    build: build,
    act: (bloc) => bloc
      ..add(const MusicTapeInitializeEvent())
      ..add(const MusicTapePlayEvent())
      ..add(const MusicTapePlayEvent()),
    wait: .zero,
    verify: (_) => verifyInOrder([
      () => playback.playLoop(paths),
      () => playback.playLoop(paths.reversed.toList()),
    ]),
  );

  late Completer<void> playing;

  blocTest<MusicTapeBloc, bool>(
    'stop during play ends stopped.',
    setUp: () {
      playing = Completer<void>();
      when(() => playback.playLoop(paths)).thenAnswer((_) => playing.future);
    },
    build: build,
    act: (bloc) async {
      bloc
        ..add(const MusicTapeInitializeEvent())
        ..add(const MusicTapePlayEvent())
        ..add(const MusicTapeStopEvent());
      await Future<void>.delayed(.zero);
      playing.complete();
      await Future<void>.delayed(.zero);
      // Closing the bloc also disposes the playback, so check before that.
      verify(playback.dispose).called(1);
    },
    expect: () => const [true, false],
  );

  blocTest<MusicTapeBloc, bool>(
    'pause and resume keep the tape on.',
    build: build,
    act: (bloc) async {
      bloc
        ..add(const MusicTapePlayEvent())
        ..add(const MusicTapePauseEvent());
      await Future<void>.delayed(.zero);
      verify(playback.pause).called(1);
      verifyNever(playback.resume);

      bloc.add(const MusicTapeResumeEvent());
      await Future<void>.delayed(.zero);
      verify(playback.resume).called(1);
      // Closing the bloc also disposes the playback, so check before that.
      verifyNever(playback.dispose);
    },
    expect: () => const [true],
  );

  blocTest<MusicTapeBloc, bool>(
    'can pause while the resumed track is still playing.',
    build: build,
    act: (bloc) async {
      final resumed = Completer<void>();
      when(playback.resume).thenAnswer((_) => resumed.future);
      bloc
        ..add(const MusicTapePlayEvent())
        ..add(const MusicTapePauseEvent())
        ..add(const MusicTapeResumeEvent())
        ..add(const MusicTapePauseEvent());
      await pumpEventQueue();
      verifyInOrder([playback.pause, playback.resume, playback.pause]);
      resumed.complete();
    },
    expect: () => const [true],
  );

  blocTest<MusicTapeBloc, bool>(
    'pause while the tracks load waits until they play.',
    setUp: () {
      playing = Completer<void>();
      when(() => playback.playLoop(paths)).thenAnswer((_) => playing.future);
    },
    build: build,
    act: (bloc) async {
      bloc
        ..add(const MusicTapePlayEvent())
        ..add(const MusicTapePauseEvent());
      await Future<void>.delayed(.zero);
      verifyNever(playback.pause);

      playing.complete();
      await Future<void>.delayed(.zero);
      verify(playback.pause).called(1);
    },
    expect: () => const [true],
  );

  blocTest<MusicTapeBloc, bool>(
    'resume plays nothing when the tape is off.',
    build: build,
    act: (bloc) => bloc.add(const MusicTapeResumeEvent()),
    wait: .zero,
    expect: () => const <bool>[],
    verify: (_) => verifyNever(createAudioPlayback.call),
  );

  blocTest<MusicTapeBloc, bool>(
    'close while the tracks load keeps the tape on.',
    setUp: () {
      playing = Completer<void>();
      when(() => playback.playLoop(paths)).thenAnswer((_) => playing.future);
      when(playback.dispose).thenAnswer(
        (_) async => playing.completeError(const AudioPlaybackException()),
      );
    },
    build: build,
    seed: () => true,
    act: (bloc) async {
      bloc.add(const MusicTapePlayEvent());
      await Future<void>.delayed(.zero);
      await bloc.close();
    },
    expect: () => const <bool>[],
    verify: (_) => verify(playback.dispose).called(1),
  );

  blocTest<MusicTapeBloc, bool>(
    'play stays off when the tracks cannot be played.',
    setUp: () => when(
      () => playback.playLoop(paths),
    ).thenThrow(const AudioPlaybackException()),
    build: build,
    seed: () => true,
    act: (bloc) async {
      bloc.add(const MusicTapePlayEvent());
      await Future<void>.delayed(.zero);
      // Closing the bloc also disposes the playback, so check before that.
      verify(playback.dispose).called(1);
    },
    expect: () => const [false],
  );

  test(
    'storageToken does not depend on the runtime type.',
    () => expect(build().storageToken, 'music_tape'),
  );
}
