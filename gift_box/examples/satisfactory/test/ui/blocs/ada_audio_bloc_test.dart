import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/ada_audio.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/ui/blocs/ada_audio_bloc.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final loadAdaAudio = MockLoadAdaAudioUseCase();
  final loadPurchasedItemIds = MockLoadPurchasedItemIdsUseCase();
  final createAudioPlayback = MockCreateAudioPlaybackUseCase();
  final playback = MockAudioPlayback();
  const audio = AdaAudio('ada.mp3', [TranscriptSegment()]);

  AdaAudioBloc build() =>
      AdaAudioBloc(loadAdaAudio, loadPurchasedItemIds, createAudioPlayback);

  setUp(() {
    when(() => loadAdaAudio('ada')).thenAnswer((_) async => audio);
    when(createAudioPlayback.call).thenReturn(playback);
    when(() => playback.play(any())).thenAnswer((_) => Future.value());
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
    setUp: () =>
        when(loadPurchasedItemIds.call).thenAnswer((_) async => const {}),
    build: build,
    act: (bloc) => bloc.add(const AdaAudioPlayUnlockEvent('ada')),
    expect: () => const [AdaAudioIdle()],
    verify: (_) => verifyNever(createAudioPlayback.call),
  );

  blocTest<AdaAudioBloc, AdaAudioState>(
    'PlayUnlock plays the unlock sound once Ada is bought.',
    setUp: () => when(
      loadPurchasedItemIds.call,
    ).thenAnswer((_) async => {ShopItemId.ada}),
    build: build,
    act: (bloc) => bloc.add(const AdaAudioPlayUnlockEvent('ada')),
    expect: () => const [AdaAudioIdle(), AdaAudioPlaying(ShopItemId.ada, 0)],
    verify: (_) =>
        verify(() => playback.play('assets/audios/ada/unlock.mp3')).called(1),
  );

  blocTest<AdaAudioBloc, AdaAudioState>(
    'PlayMain plays the comment and returns to idle.',
    setUp: () => when(
      loadPurchasedItemIds.call,
    ).thenAnswer((_) async => {ShopItemId.ada}),
    build: build,
    act: (bloc) async {
      bloc.add(const AdaAudioPlayUnlockEvent('ada'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const AdaAudioPlayMainEvent());
    },
    expect: () => const [
      AdaAudioIdle(),
      AdaAudioPlaying(ShopItemId.ada, 0),
      AdaAudioIdle(),
    ],
    verify: (_) => verify(() => playback.play('ada.mp3')).called(1),
  );
}
