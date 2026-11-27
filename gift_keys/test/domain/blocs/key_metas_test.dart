import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/blocs/key_metas/bloc.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/key_meta.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';
import 'package:gift_keys/injector.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final imageRepository = MockImageRepository();
  final keyRepository = MockKeyRepository();

  setUpAll(
    () => Injector.instance
      ..registerSingleton<ImageRepository>(imageRepository)
      ..registerSingleton<KeyRepository>(keyRepository),
  );

  tearDownAll(Injector.instance.reset);

  test(
    'initial state is KeyMetasLoadInProgress.',
    () => expect(KeyMetasBloc().state, const KeyMetasLoadInProgress()),
  );

  group('KeyMetasInitializeEvent', () {
    blocTest<KeyMetasBloc, KeyMetasState>(
      'emits KeyMetasLoadOnSuccess sorted correctly.',
      setUp: () => when(keyRepository.loadKeyMetas).thenAnswer(
        (_) async => [
          GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime.utc(2025)),
          GiftKeyMeta(id: 2, name: 'Name', birthday: DateTime.utc(2025, 2)),
        ],
      ),
      build: KeyMetasBloc.new,
      act: (bloc) => bloc.add(const KeyMetasInitializeEvent()),
      expect: () => [
        const KeyMetasLoadInProgress(),
        KeyMetasLoadOnSuccess([
          GiftKeyMeta(id: 2, name: 'Name', birthday: DateTime.utc(2025, 2)),
          GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime.utc(2025)),
        ]),
      ],
      verify: (_) => verify(keyRepository.loadKeyMetas).called(1),
    );

    blocTest<KeyMetasBloc, KeyMetasState>(
      'emits KeyMetasLoadOnFailure when KeyStorageException is thrown.',
      setUp: () => when(
        keyRepository.loadKeyMetas,
      ).thenThrow(const KeyStorageException()),
      build: KeyMetasBloc.new,
      act: (bloc) => bloc.add(const KeyMetasInitializeEvent()),
      expect: () => const [KeyMetasLoadInProgress(), KeyMetasLoadOnFailure()],
      verify: (_) => verify(keyRepository.loadKeyMetas).called(1),
    );
  });

  group('KeyMetasAddEvent', () {
    blocTest<KeyMetasBloc, KeyMetasState>(
      'emits nothing when state is KeyMetasLoadInProgress.',
      build: KeyMetasBloc.new,
      act: (bloc) => bloc.add(
        KeyMetasAddEvent(
          GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime.utc(2025)),
        ),
      ),
      expect: () => const <KeyMetasState>[],
    );

    blocTest<KeyMetasBloc, KeyMetasState>(
      'emits KeyMetasLoadOnSuccess sorted correctly.',
      build: KeyMetasBloc.new,
      seed: () => KeyMetasLoadOnSuccess([
        GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime.utc(2025)),
      ]),
      act: (bloc) => bloc.add(
        KeyMetasAddEvent(
          GiftKeyMeta(id: 2, name: 'Name', birthday: DateTime.utc(2025, 2)),
        ),
      ),
      expect: () => [
        KeyMetasAddOnSuccess(0, [
          GiftKeyMeta(id: 2, name: 'Name', birthday: DateTime.utc(2025, 2)),
          GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime.utc(2025)),
        ]),
      ],
    );
  });

  group('KeyMetasDeleteEvent', () {
    blocTest<KeyMetasBloc, KeyMetasState>(
      'emits nothing when state is KeyMetasLoadInProgress.',
      build: KeyMetasBloc.new,
      act: (bloc) => bloc.add(const KeyMetasDeleteEvent(1)),
      expect: () => const <KeyMetasState>[],
    );

    blocTest<KeyMetasBloc, KeyMetasState>(
      'emits KeyMetasDeleteOnSuccess.',
      build: KeyMetasBloc.new,
      seed: () => KeyMetasLoadOnSuccess([
        GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime.utc(2025)),
      ]),
      act: (bloc) => bloc.add(const KeyMetasDeleteEvent(1)),
      expect: () => const [KeyMetasDeleteOnSuccess([])],
    );
  });

  group('KeyMetasUpdateEvent', () {
    blocTest<KeyMetasBloc, KeyMetasState>(
      'emits nothing when state is KeyMetasLoadInProgress.',
      build: KeyMetasBloc.new,
      act: (bloc) => bloc.add(
        KeyMetasUpdateEvent(
          GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime.utc(2025)),
        ),
      ),
      expect: () => const <KeyMetasState>[],
    );

    blocTest<KeyMetasBloc, KeyMetasState>(
      'emits KeyMetasUpdateOnSuccess.',
      build: KeyMetasBloc.new,
      seed: () => KeyMetasLoadOnSuccess([
        GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime.utc(2025)),
        GiftKeyMeta(id: 2, name: 'Name', birthday: DateTime.utc(2025, 2)),
      ]),
      act: (bloc) => bloc.add(
        KeyMetasUpdateEvent(
          GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime.utc(2025, 3)),
        ),
      ),
      expect: () => [
        KeyMetasUpdateOnSuccess(0, [
          GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime.utc(2025, 3)),
          GiftKeyMeta(id: 2, name: 'Name', birthday: DateTime.utc(2025, 2)),
        ]),
      ],
    );
  });

  group('KeyMetasResetEvent', () {
    blocTest<KeyMetasBloc, KeyMetasState>(
      'emits nothing when state is KeyMetasLoadInProgress.',
      build: KeyMetasBloc.new,
      act: (bloc) => bloc.add(const KeyMetasResetEvent()),
      expect: () => const <KeyMetasState>[],
    );

    blocTest(
      'emits KeyMetasLoadOnSuccess.',
      setUp: () {
        when(
          keyRepository.deleteKeys,
        ).thenAnswer((_) => Future<void>.value());
        when(
          imageRepository.deleteAllImages,
        ).thenAnswer((_) => Future<void>.value());
      },
      build: KeyMetasBloc.new,
      seed: () => KeyMetasLoadOnSuccess([
        GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime.utc(2025)),
      ]),
      act: (bloc) => bloc.add(const KeyMetasResetEvent()),
      expect: () => const [KeyMetasLoadInProgress(), KeyMetasLoadOnSuccess([])],
      verify: (_) {
        final verifications = verifyInOrder([
          keyRepository.deleteKeys,
          imageRepository.deleteAllImages,
        ]);
        for (final verification in verifications) {
          verification.called(1);
        }
      },
    );

    blocTest(
      'emits KeyMetasResetOnFailure when KeyStorageException is thrown.',
      build: KeyMetasBloc.new,
      setUp: () => when(
        keyRepository.deleteKeys,
      ).thenThrow(const KeyStorageException()),
      act: (bloc) => bloc.add(const KeyMetasResetEvent()),
      seed: () => KeyMetasLoadOnSuccess([
        GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime.utc(2025)),
      ]),
      expect: () => [
        const KeyMetasLoadInProgress(),
        KeyMetasResetOnFailure([
          GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime.utc(2025)),
        ]),
      ],
      verify: (_) {
        verify(keyRepository.deleteKeys).called(1);
        verifyNever(imageRepository.deleteAllImages);
      },
    );
  });
}
