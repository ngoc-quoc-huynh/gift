import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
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
    wait: Duration.zero,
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
      await Future<void>.delayed(Duration.zero);
      bloc.add(const MusicTapeStopEvent());
    },
    wait: Duration.zero,
    expect: () => const [true, false],
    verify: (_) => verify(playback.dispose).called(1),
  );

  blocTest<MusicTapeBloc, bool>(
    'initialize resumes playing when the tape was on.',
    build: build,
    seed: () => true,
    act: (bloc) => bloc.add(const MusicTapeInitializeEvent()),
    wait: Duration.zero,
    verify: (_) => verify(() => playback.playLoop(paths)).called(1),
  );

  test(
    'storageToken does not depend on the runtime type.',
    () => expect(build().storageToken, 'music_tape'),
  );
}
