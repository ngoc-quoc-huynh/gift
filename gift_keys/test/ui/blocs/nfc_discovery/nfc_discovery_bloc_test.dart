import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/nfc_exception.dart';
import 'package:gift_keys/ui/blocs/nfc_discovery/nfc_discovery_bloc.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final watchNfcTags = MockWatchNfcTagsUseCase();
  final connectGiftKey = MockConnectGiftKeyUseCase();
  const aid = 'F000000001';
  const password = '1234';

  NfcDiscoveryBloc build() => NfcDiscoveryBloc(watchNfcTags, connectGiftKey);

  Future<bool> connect() => connectGiftKey(aid: aid, password: password);

  void initialize(NfcDiscoveryBloc bloc) =>
      bloc.add(const NfcDiscoveryInitializeEvent(aid: aid, password: password));

  var isPaused = false;
  var isResumed = false;

  tearDown(() {
    isPaused = false;
    isResumed = false;
    reset(watchNfcTags);
    reset(connectGiftKey);
  });

  test(
    'initial state is NfcDiscoveryLoadInProgress.',
    () => expect(build().state, const NfcDiscoveryLoadInProgress()),
  );

  group('NfcDiscoveryInitializeEvent', () {
    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'emits NfcDiscoveryConnectInProgress.',
      setUp: () => when(
        watchNfcTags.call,
      ).thenAnswer((_) => const Stream<void>.empty()),
      build: build,
      act: (bloc) => bloc.add(
        const NfcDiscoveryInitializeEvent(aid: aid, password: password),
      ),
      expect: () => const [
        NfcDiscoveryLoadInProgress(),
        NfcDiscoveryConnectInProgress(aid: aid, password: password),
      ],
      verify: (_) => verify(watchNfcTags.call).called(1),
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'connects when a tag is discovered.',
      setUp: () {
        when(watchNfcTags.call).thenAnswer((_) => Stream<void>.value(null));
        when(connect).thenAnswer((_) async => true);
      },
      build: build,
      act: (bloc) => bloc.add(
        const NfcDiscoveryInitializeEvent(aid: aid, password: password),
      ),
      expect: () => const [
        NfcDiscoveryLoadInProgress(),
        NfcDiscoveryConnectInProgress(aid: aid, password: password),
        NfcDiscoveryConnectOnSuccess(aid: aid, password: password),
      ],
      verify: (_) => verify(connect).called(1),
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'emits NfcDiscoveryLoadOnFailure if NFC is unavailable.',
      setUp: () => when(watchNfcTags.call).thenAnswer(
        (_) => Stream.error(const NfcUnavailableException()),
      ),
      build: build,
      act: initialize,
      expect: () => const [
        NfcDiscoveryLoadInProgress(),
        NfcDiscoveryConnectInProgress(aid: aid, password: password),
        NfcDiscoveryLoadOnFailure(),
      ],
      verify: (_) => verifyNever(connect),
    );
  });

  group('NfcDiscoverySendCommandEvent', () {
    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'emits NfcDiscoveryConnectOnSuccess.',
      setUp: () => when(connect).thenAnswer((_) async => true),
      build: build,
      seed: () =>
          const NfcDiscoveryConnectInProgress(aid: aid, password: password),
      act: (bloc) => bloc.add(const NfcDiscoverySendCommandEvent()),
      expect: () => const [
        NfcDiscoveryConnectOnSuccess(aid: aid, password: password),
      ],
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'emits NfcDiscoveryConnectOnFailure when the key is rejected.',
      setUp: () => when(connect).thenAnswer((_) async => false),
      build: build,
      seed: () =>
          const NfcDiscoveryConnectInProgress(aid: aid, password: password),
      act: (bloc) => bloc.add(const NfcDiscoverySendCommandEvent()),
      expect: () => const [
        NfcDiscoveryConnectOnFailure(aid: aid, password: password),
      ],
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'emits NfcDiscoveryConnectOnFailure when the tag connection fails.',
      setUp: () => when(connect).thenThrow(const NfcConnectionException()),
      build: build,
      seed: () =>
          const NfcDiscoveryConnectInProgress(aid: aid, password: password),
      act: (bloc) => bloc.add(const NfcDiscoverySendCommandEvent()),
      expect: () => const [
        NfcDiscoveryConnectOnFailure(aid: aid, password: password),
      ],
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'retries after a failure.',
      setUp: () => when(connect).thenAnswer((_) async => true),
      build: build,
      seed: () =>
          const NfcDiscoveryConnectOnFailure(aid: aid, password: password),
      act: (bloc) => bloc.add(const NfcDiscoverySendCommandEvent()),
      expect: () => const [
        NfcDiscoveryConnectInProgress(aid: aid, password: password),
        NfcDiscoveryConnectOnSuccess(aid: aid, password: password),
      ],
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'emits nothing before initialization.',
      build: build,
      act: (bloc) => bloc.add(const NfcDiscoverySendCommandEvent()),
      expect: () => const <NfcDiscoveryState>[],
      verify: (_) => verifyNever(connect),
    );
  });

  group('NfcDiscoveryPauseEvent', () {
    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'emits nothing if state is NfcDiscoveryConnectOnSuccess.',
      build: build,
      seed: () =>
          const NfcDiscoveryConnectOnSuccess(aid: aid, password: password),
      act: (bloc) => bloc.add(const NfcDiscoveryPauseEvent()),
      expect: () => const <NfcDiscoveryState>[],
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'pauses discovery if state is NfcDiscoveryConnectInProgress.',
      setUp: () => when(watchNfcTags.call).thenAnswer(
        (_) => StreamController<void>(onPause: () => isPaused = true).stream,
      ),
      build: build,
      act: (bloc) async {
        initialize(bloc);
        await pumpEventQueue();
        bloc.add(const NfcDiscoveryPauseEvent());
      },
      expect: () => const [
        NfcDiscoveryLoadInProgress(),
        NfcDiscoveryConnectInProgress(aid: aid, password: password),
      ],
      verify: (_) => expect(isPaused, isTrue),
    );
  });

  group('NfcDiscoveryResumeEvent', () {
    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'emits nothing if state is NfcDiscoveryConnectOnSuccess.',
      build: build,
      seed: () =>
          const NfcDiscoveryConnectOnSuccess(aid: aid, password: password),
      act: (bloc) => bloc.add(const NfcDiscoveryResumeEvent()),
      expect: () => const <NfcDiscoveryState>[],
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'resumes discovery if state is NfcDiscoveryConnectInProgress.',
      setUp: () => when(watchNfcTags.call).thenAnswer(
        (_) => StreamController<void>(onResume: () => isResumed = true).stream,
      ),
      build: build,
      act: (bloc) async {
        initialize(bloc);
        await pumpEventQueue();
        bloc
          ..add(const NfcDiscoveryPauseEvent())
          ..add(const NfcDiscoveryResumeEvent());
      },
      expect: () => const [
        NfcDiscoveryLoadInProgress(),
        NfcDiscoveryConnectInProgress(aid: aid, password: password),
      ],
      verify: (_) => expect(isResumed, isTrue),
    );
  });
}
