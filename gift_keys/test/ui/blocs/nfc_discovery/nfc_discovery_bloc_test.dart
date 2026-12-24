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
  const newAid = 'F000000002';
  const newPassword = '5678';

  final tagControllers = <StreamController<void>>[];
  StreamController<void> tags() => tagControllers.last;

  NfcDiscoveryBloc build() => NfcDiscoveryBloc(watchNfcTags, connectGiftKey);

  Future<bool> connect() => connectGiftKey(aid: aid, password: password);

  Future<bool> connectNew() =>
      connectGiftKey(aid: newAid, password: newPassword);

  void initialize(NfcDiscoveryBloc bloc) =>
      bloc.add(const NfcDiscoveryInitializeEvent(aid: aid, password: password));

  void initializeNew(NfcDiscoveryBloc bloc) => bloc.add(
    const NfcDiscoveryInitializeEvent(aid: newAid, password: newPassword),
  );

  Future<void> discoverTag(NfcDiscoveryBloc bloc) async {
    initialize(bloc);
    await pumpEventQueue();
    tags().add(null);
  }

  setUp(() {
    tagControllers.clear();
    when(watchNfcTags.call).thenAnswer((_) {
      final controller = StreamController<void>(
        // A cancel takes a timer tick, like the platform channel behind it.
        onCancel: () => Future<void>.delayed(.zero),
      );
      tagControllers.add(controller);

      return controller.stream;
    });
  });

  tearDown(() {
    reset(watchNfcTags);
    reset(connectGiftKey);
  });

  test(
    'initial state is NfcDiscoveryLoadInProgress.',
    () => expect(build().state, const NfcDiscoveryLoadInProgress()),
  );

  group('NfcDiscoveryInitializeEvent', () {
    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'emits NfcDiscoveryConnectInProgress and listens for tags.',
      build: build,
      act: (bloc) async {
        initialize(bloc);
        await pumpEventQueue();
        expect(tags().hasListener, isTrue);
      },
      expect: () => const [
        NfcDiscoveryLoadInProgress(),
        NfcDiscoveryConnectInProgress(),
      ],
      verify: (_) => verify(watchNfcTags.call).called(1),
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'connects when a tag is discovered and stops listening.',
      setUp: () => when(connect).thenAnswer((_) async => true),
      build: build,
      act: (bloc) async {
        await discoverTag(bloc);
        await pumpEventQueue();
        expect(tags().hasListener, isFalse);
      },
      expect: () => const [
        NfcDiscoveryLoadInProgress(),
        NfcDiscoveryConnectInProgress(),
        NfcDiscoveryConnectOnSuccess(),
      ],
      verify: (_) => verify(connect).called(1),
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'emits NfcDiscoveryLoadOnFailure when NFC is unavailable.',
      build: build,
      act: (bloc) async {
        initialize(bloc);
        await pumpEventQueue();
        tags().addError(const NfcUnavailableException());
        await pumpEventQueue();
        expect(tags().hasListener, isFalse);
      },
      expect: () => const [
        NfcDiscoveryLoadInProgress(),
        NfcDiscoveryConnectInProgress(),
        NfcDiscoveryLoadOnFailure(),
      ],
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'emits NfcDiscoveryConnectInterrupted and keeps listening when a tag is '
      'lost while connecting.',
      build: build,
      act: (bloc) async {
        initialize(bloc);
        await pumpEventQueue();
        tags().addError(const NfcConnectionException());
        await pumpEventQueue();
        expect(tags().hasListener, isTrue);
      },
      skip: 2,
      expect: () => const [NfcDiscoveryConnectInterrupted()],
    );

    test('emits a failure and rethrows unexpected stream errors.', () async {
      final errors = <Object>[];
      late NfcDiscoveryBloc bloc;

      await runZonedGuarded(
        () async {
          bloc = build();
          addTearDown(bloc.close);
          initialize(bloc);
          await pumpEventQueue();
          tags().addError(StateError('bug'));
          await pumpEventQueue();
        },
        (error, _) => errors.add(error),
      );

      expect(errors, [isA<StateError>()]);
      expect(bloc.state, const NfcDiscoveryLoadOnFailure());
      expect(tags().hasListener, isFalse);
    });

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'emits NfcDiscoveryLoadOnFailure when the tag stream ends.',
      build: build,
      act: (bloc) async {
        initialize(bloc);
        await pumpEventQueue();
        await tags().close();
      },
      expect: () => const [
        NfcDiscoveryLoadInProgress(),
        NfcDiscoveryConnectInProgress(),
        NfcDiscoveryLoadOnFailure(),
      ],
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'replaces the previous discovery and its credentials.',
      setUp: () => when(connectNew).thenAnswer((_) async => true),
      build: build,
      act: (bloc) async {
        initialize(bloc);
        await pumpEventQueue();
        initializeNew(bloc);
        await pumpEventQueue();
        tags().add(null);
      },
      skip: 2,
      expect: () => const [
        NfcDiscoveryLoadInProgress(),
        NfcDiscoveryConnectInProgress(),
        NfcDiscoveryConnectOnSuccess(),
      ],
      verify: (_) {
        expect(tagControllers, hasLength(2));
        expect(tagControllers.first.hasListener, isFalse);
        verifyNever(connect);
        verify(connectNew).called(1);
      },
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'ignores unchanged credentials and keeps the exchange running.',
      build: build,
      act: (bloc) async {
        final result = Completer<bool>();
        when(connect).thenAnswer((_) => result.future);
        await discoverTag(bloc);
        await pumpEventQueue();
        initialize(bloc);
        await pumpEventQueue();
        result.complete(true);
      },
      expect: () => const [
        NfcDiscoveryLoadInProgress(),
        NfcDiscoveryConnectInProgress(),
        NfcDiscoveryConnectOnSuccess(),
      ],
      verify: (_) => verify(watchNfcTags.call).called(1),
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'keeps one listener when the key changes quickly.',
      build: build,
      act: (bloc) async {
        initialize(bloc);
        await pumpEventQueue();
        initializeNew(bloc);
        initializeNew(bloc);
        await pumpEventQueue();
        expect(tagControllers.where((c) => c.hasListener), hasLength(1));
      },
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'drops the result of an exchange that started before a new key.',
      setUp: () => when(connectNew).thenAnswer((_) async => false),
      build: build,
      act: (bloc) async {
        final oldResult = Completer<bool>();
        when(connect).thenAnswer((_) => oldResult.future);
        await discoverTag(bloc);
        await pumpEventQueue();
        initializeNew(bloc);
        await pumpEventQueue();
        oldResult.complete(true);
        await pumpEventQueue();
        tags().add(null);
      },
      expect: () => const [
        NfcDiscoveryLoadInProgress(),
        NfcDiscoveryConnectInProgress(),
        NfcDiscoveryLoadInProgress(),
        NfcDiscoveryConnectInProgress(),
        NfcDiscoveryConnectOnFailure(),
      ],
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'drops the result of an exchange that ends after the tag stream.',
      build: build,
      act: (bloc) async {
        final result = Completer<bool>();
        when(connect).thenAnswer((_) => result.future);
        await discoverTag(bloc);
        await pumpEventQueue();
        await tags().close();
        await pumpEventQueue();
        result.completeError(const NfcConnectionException());
      },
      expect: () => const [
        NfcDiscoveryLoadInProgress(),
        NfcDiscoveryConnectInProgress(),
        NfcDiscoveryLoadOnFailure(),
      ],
    );
  });

  group('NfcDiscoverySendCommandEvent', () {
    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'emits NfcDiscoveryConnectOnFailure and keeps listening when the key is '
      'rejected.',
      setUp: () => when(connect).thenAnswer((_) async => false),
      build: build,
      act: (bloc) async {
        await discoverTag(bloc);
        await pumpEventQueue();
        expect(tags().hasListener, isTrue);
      },
      skip: 2,
      expect: () => const [NfcDiscoveryConnectOnFailure()],
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'emits NfcDiscoveryConnectOnFailure again for a repeated rejection.',
      setUp: () => when(connect).thenAnswer((_) async => false),
      build: build,
      act: (bloc) async {
        await discoverTag(bloc);
        await pumpEventQueue();
        tags().add(null);
      },
      skip: 2,
      expect: () => const [
        NfcDiscoveryConnectOnFailure(),
        NfcDiscoveryConnectInProgress(),
        NfcDiscoveryConnectOnFailure(),
      ],
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'emits NfcDiscoveryConnectInterrupted and keeps listening when the tag '
      'connection is lost.',
      setUp: () => when(connect).thenThrow(const NfcConnectionException()),
      build: build,
      act: (bloc) async {
        await discoverTag(bloc);
        await pumpEventQueue();
        expect(tags().hasListener, isTrue);
      },
      skip: 2,
      expect: () => const [NfcDiscoveryConnectInterrupted()],
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'retries after an interruption.',
      setUp: () {
        var calls = 0;
        when(connect).thenAnswer((_) async {
          if (calls++ == 0) throw const NfcConnectionException();
          return true;
        });
      },
      build: build,
      act: (bloc) async {
        await discoverTag(bloc);
        await pumpEventQueue();
        tags().add(null);
      },
      skip: 2,
      expect: () => const [
        NfcDiscoveryConnectInterrupted(),
        NfcDiscoveryConnectInProgress(),
        NfcDiscoveryConnectOnSuccess(),
      ],
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'drops tags while an exchange runs.',
      setUp: () {
        final result = Completer<bool>();
        when(connect).thenAnswer((_) => result.future);
        addTearDown(() => result.complete(false));
      },
      build: build,
      act: (bloc) async {
        await discoverTag(bloc);
        tags().add(null);
        await pumpEventQueue();
      },
      verify: (_) => verify(connect).called(1),
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'ignores tags after a success.',
      setUp: () => when(connect).thenAnswer((_) async => true),
      build: build,
      act: (bloc) async {
        await discoverTag(bloc);
        await pumpEventQueue();
        bloc.add(const NfcDiscoverySendCommandEvent());
      },
      skip: 3,
      expect: () => const <NfcDiscoveryState>[],
      verify: (_) => verify(connect).called(1),
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'emits nothing before initialization.',
      build: build,
      act: (bloc) => bloc.add(const NfcDiscoverySendCommandEvent()),
      expect: () => const <NfcDiscoveryState>[],
    );
  });

  group('NfcDiscoveryPauseEvent', () {
    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'ignores a success received while paused and listens again on resume.',
      build: build,
      act: (bloc) async {
        final result = Completer<bool>();
        when(connect).thenAnswer((_) => result.future);
        await discoverTag(bloc);
        await pumpEventQueue();
        verify(connect).called(1);

        bloc.add(const NfcDiscoveryPauseEvent());
        await pumpEventQueue();
        expect(tags().hasListener, isFalse);
        result.complete(true);
        await pumpEventQueue();

        bloc.add(const NfcDiscoveryResumeEvent());
        await pumpEventQueue();
        expect(tags().hasListener, isTrue);
      },
      expect: () => const [
        NfcDiscoveryLoadInProgress(),
        NfcDiscoveryConnectInProgress(),
      ],
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'stops listening, so the reader turns off.',
      build: build,
      act: (bloc) async {
        initialize(bloc);
        await pumpEventQueue();
        bloc.add(const NfcDiscoveryPauseEvent());
        await pumpEventQueue();
        expect(tags().hasListener, isFalse);
      },
      skip: 2,
      expect: () => const <NfcDiscoveryState>[],
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'is ended by a new key, which listens again.',
      build: build,
      act: (bloc) async {
        initialize(bloc);
        await pumpEventQueue();
        bloc.add(const NfcDiscoveryPauseEvent());
        initializeNew(bloc);
        await pumpEventQueue();
        expect(tags().hasListener, isTrue);
      },
      verify: (_) => expect(tagControllers, hasLength(2)),
    );
  });

  group('NfcDiscoveryResumeEvent', () {
    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'listens again without replaying old tags.',
      setUp: () => when(connect).thenAnswer((_) async => false),
      build: build,
      act: (bloc) async {
        initialize(bloc);
        await pumpEventQueue();
        bloc.add(const NfcDiscoveryPauseEvent());
        await pumpEventQueue();
        tagControllers.first.add(null);
        bloc.add(const NfcDiscoveryResumeEvent());
        await pumpEventQueue();
        expect(tags().hasListener, isTrue);
      },
      verify: (_) {
        expect(tagControllers, hasLength(2));
        verifyNever(connect);
      },
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'listens with the newest key after a pause.',
      setUp: () => when(connectNew).thenAnswer((_) async => true),
      build: build,
      act: (bloc) async {
        initialize(bloc);
        await pumpEventQueue();
        bloc
          ..add(const NfcDiscoveryPauseEvent())
          ..add(const NfcDiscoveryResumeEvent());
        initializeNew(bloc);
        await pumpEventQueue();
        expect(tagControllers.where((c) => c.hasListener), hasLength(1));
        tags().add(null);
      },
      verify: (_) {
        verify(connectNew).called(1);
      },
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'does not listen again after a success.',
      setUp: () => when(connect).thenAnswer((_) async => true),
      build: build,
      act: (bloc) async {
        await discoverTag(bloc);
        await pumpEventQueue();
        bloc
          ..add(const NfcDiscoveryPauseEvent())
          ..add(const NfcDiscoveryResumeEvent());
      },
      verify: (_) => verify(watchNfcTags.call).called(1),
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'does not listen again after NFC failed.',
      build: build,
      act: (bloc) async {
        initialize(bloc);
        await pumpEventQueue();
        tags().addError(const NfcUnavailableException());
        await pumpEventQueue();
        bloc.add(const NfcDiscoveryResumeEvent());
      },
      verify: (_) => verify(watchNfcTags.call).called(1),
    );

    blocTest<NfcDiscoveryBloc, NfcDiscoveryState>(
      'does nothing before initialization.',
      build: build,
      act: (bloc) => bloc.add(const NfcDiscoveryResumeEvent()),
      expect: () => const <NfcDiscoveryState>[],
      verify: (_) => verifyNever(watchNfcTags.call),
    );
  });

  test('close stops listening.', () async {
    final bloc = build();
    initialize(bloc);
    await pumpEventQueue();

    await bloc.close();

    expect(tags().hasListener, isFalse);
  });
}
