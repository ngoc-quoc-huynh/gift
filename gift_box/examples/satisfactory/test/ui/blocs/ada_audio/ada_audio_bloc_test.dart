import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/audio_exception.dart';
import 'package:gift_box_satisfactory/domain/models/ada_audio.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/ui/blocs/ada_audio/ada_audio_bloc.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final loadAdaAudio = MockLoadAdaAudioUseCase();
  final loadPurchasedItemIds = MockLoadPurchasedItemIdsUseCase();
  final createAudioPlayback = MockCreateAudioPlaybackUseCase();
  final playback = MockAudioPlayback();
  const audio = AdaAudio('ada.mp3', [TranscriptSegment()]);

  AdaAudioBloc build() =>
      AdaAudioBloc(loadAdaAudio, loadPurchasedItemIds, createAudioPlayback);

  When<Future<Set<ShopItemId>>> whenLoadPurchasedItemIds() =>
      when(loadPurchasedItemIds.call);

  setUp(() {
    when(() => loadAdaAudio(ShopItemId.ada)).thenAnswer((_) async => audio);
    when(createAudioPlayback.call).thenReturn(playback);
    when(() => playback.load(any())).thenAnswer((_) => Future.value());
    when(playback.play).thenAnswer((_) => Future.value());
    when(() => playback.positions).thenAnswer((_) => const Stream.empty());
    when(playback.dispose).thenAnswer((_) => Future.value());
  });

  tearDown(() {
    reset(loadAdaAudio);
    reset(loadPurchasedItemIds);
    reset(createAudioPlayback);
    reset(playback);
  });

  test(
    'initial state is AdaAudioIdle.',
    () => expect(build().state, const AdaAudioIdle()),
  );

  blocTest<AdaAudioBloc, AdaAudioState>(
    'PlayUnlock stays idle while Ada is locked.',
    setUp: () => whenLoadPurchasedItemIds().thenAnswer((_) async => const {}),
    build: build,
    act: (bloc) => bloc.add(const AdaAudioPlayUnlockEvent(ShopItemId.ada)),
    expect: () => const [AdaAudioIdle()],
    verify: (_) => verifyNever(createAudioPlayback.call),
  );

  blocTest<AdaAudioBloc, AdaAudioState>(
    'PlayUnlock plays the unlock sound once Ada is bought.',
    setUp: () =>
        whenLoadPurchasedItemIds().thenAnswer((_) async => {ShopItemId.ada}),
    build: build,
    act: (bloc) => bloc.add(const AdaAudioPlayUnlockEvent(ShopItemId.ada)),
    expect: () => const [AdaAudioIdle(), AdaAudioPlaying(.ada, 0)],
    verify: (_) => verifyInOrder([
      () => playback.load('assets/audios/ada/unlock.mp3'),
      playback.play,
    ]),
  );

  blocTest<AdaAudioBloc, AdaAudioState>(
    'PlayMain follows the transcript only after the comment is loaded.',
    setUp: () =>
        whenLoadPurchasedItemIds().thenAnswer((_) async => {ShopItemId.ada}),
    build: build,
    act: (bloc) async {
      bloc.add(const AdaAudioPlayUnlockEvent(ShopItemId.ada));
      await Future<void>.delayed(.zero);
      bloc.add(const AdaAudioPlayMainEvent());
    },
    verify: (_) => verifyInOrder([
      () => playback.load('ada.mp3'),
      () => playback.positions,
      playback.play,
    ]),
  );

  blocTest<AdaAudioBloc, AdaAudioState>(
    'PlayMain plays the comment and returns to idle.',
    setUp: () =>
        whenLoadPurchasedItemIds().thenAnswer((_) async => {ShopItemId.ada}),
    build: build,
    act: (bloc) async {
      bloc.add(const AdaAudioPlayUnlockEvent(ShopItemId.ada));
      await Future<void>.delayed(.zero);
      bloc.add(const AdaAudioPlayMainEvent());
      await Future<void>.delayed(.zero);
      // Closing the bloc also disposes the playback, so check before that.
      verify(playback.dispose).called(1);
    },
    expect: () => const [
      AdaAudioIdle(),
      AdaAudioPlaying(.ada, 0),
      AdaAudioIdle(),
    ],
    verify: (_) => verify(() => playback.load('ada.mp3')).called(1),
  );

  test('PlayUnlock is not stopped by a restarted unlock.', () async {
    final secondPlayback = MockAudioPlayback();
    var created = 0;
    whenLoadPurchasedItemIds().thenAnswer((_) async => {ShopItemId.ada});
    when(() => loadAdaAudio(ShopItemId.darkMode))
        .thenAnswer((_) async => audio);
    when(createAudioPlayback.call).thenAnswer(
      (_) => created++ == 0 ? playback : secondPlayback,
    );
    when(() => secondPlayback.load(any())).thenAnswer((_) => Future.value());
    when(secondPlayback.play).thenAnswer((_) => Future.value());
    when(secondPlayback.dispose).thenAnswer((_) => Future.value());

    final bloc = build()..add(const AdaAudioPlayUnlockEvent(ShopItemId.ada));
    await Future<void>.delayed(.zero);
    bloc
      ..add(const AdaAudioPlayUnlockEvent(ShopItemId.darkMode))
      ..add(const AdaAudioPlayUnlockEvent(ShopItemId.darkMode));
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(bloc.state, const AdaAudioPlaying(.darkMode, 0));
    verifyNever(secondPlayback.dispose);
    await bloc.close();
  });

  test('PlayUnlock is not stopped by the previous comment.', () async {
    final firstPlayback = MockAudioPlayback();
    final secondPlayback = MockAudioPlayback();
    final mainAudio = Completer<void>();
    var created = 0;
    whenLoadPurchasedItemIds().thenAnswer((_) async => {ShopItemId.ada});
    when(() => loadAdaAudio(ShopItemId.darkMode))
        .thenAnswer((_) async => audio);
    when(createAudioPlayback.call).thenAnswer(
      (_) => created++ == 0 ? firstPlayback : secondPlayback,
    );
    for (final playback in [firstPlayback, secondPlayback]) {
      when(() => playback.load(any())).thenAnswer((_) => Future.value());
      when(playback.play).thenAnswer((_) => Future.value());
      when(() => playback.positions).thenAnswer((_) => const Stream.empty());
      when(playback.dispose).thenAnswer((_) => Future.value());
    }
    var firstPlays = 0;
    when(firstPlayback.play).thenAnswer(
      (_) => firstPlays++ == 0 ? Future.value() : mainAudio.future,
    );

    final bloc = build()..add(const AdaAudioPlayUnlockEvent(ShopItemId.ada));
    await Future<void>.delayed(.zero);
    bloc.add(const AdaAudioPlayMainEvent());
    await Future<void>.delayed(.zero);
    bloc.add(const AdaAudioPlayUnlockEvent(ShopItemId.darkMode));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    mainAudio.complete();
    await Future<void>.delayed(.zero);

    expect(bloc.state, const AdaAudioPlaying(.darkMode, 0));
    verifyNever(secondPlayback.dispose);
    await bloc.close();
  });

  blocTest<AdaAudioBloc, AdaAudioState>(
    'returns to idle when the comment cannot be played.',
    setUp: () {
      whenLoadPurchasedItemIds().thenAnswer((_) async => {ShopItemId.ada});
      when(
        () => playback.load('ada.mp3'),
      ).thenThrow(const AudioPlaybackException());
    },
    build: build,
    act: (bloc) async {
      bloc.add(const AdaAudioPlayUnlockEvent(ShopItemId.ada));
      await Future<void>.delayed(.zero);
      bloc.add(const AdaAudioPlayMainEvent());
      await Future<void>.delayed(.zero);
      // Closing the bloc also disposes the playback, so check before that.
      verify(playback.dispose).called(1);
    },
    expect: () => const [
      AdaAudioIdle(),
      AdaAudioPlaying(.ada, 0),
      AdaAudioIdle(),
    ],
    errors: () => const <Object>[],
  );

  blocTest<AdaAudioBloc, AdaAudioState>(
    'returns to idle when the unlock sound cannot be played.',
    setUp: () {
      whenLoadPurchasedItemIds().thenAnswer((_) async => {ShopItemId.ada});
      when(
        () => playback.load('assets/audios/ada/unlock.mp3'),
      ).thenThrow(const AudioPlaybackException());
    },
    build: build,
    act: (bloc) async {
      bloc.add(const AdaAudioPlayUnlockEvent(ShopItemId.ada));
      await Future<void>.delayed(.zero);
      // Closing the bloc also disposes the playback, so check before that.
      verify(playback.dispose).called(1);
    },
    expect: () => const [
      AdaAudioIdle(),
      AdaAudioPlaying(.ada, 0),
      AdaAudioIdle(),
    ],
    errors: () => const <Object>[],
  );
}
