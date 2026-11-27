import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/blocs/key_form/bloc.dart';
import 'package:gift_keys/domain/exceptions/image_exception.dart';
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

  tearDown(() {
    reset(imageRepository);
    reset(keyRepository);
  });

  tearDownAll(Injector.instance.reset);

  test(
    'initial state is KeyFormInitial.',
    () => expect(KeyFormBloc().state, const KeyFormInitial()),
  );

  group('KeyFormAddEvent', () {
    blocTest<KeyFormBloc, KeyFormState>(
      'emits KeyFormLoadOnFailure when the image cannot be stored.',
      setUp: () {
        when(
          () => keyRepository.saveKey(
            name: 'Name',
            birthday: DateTime.utc(2025),
            aid: 'F000000001',
            password: '1234',
          ),
        ).thenAnswer(
          (_) async =>
              GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime.utc(2025)),
        );
        when(
          () => imageRepository.moveImageToAppDir('test.webp', 1),
        ).thenThrow(const ImageStorageException());
      },
      build: KeyFormBloc.new,
      act: (bloc) => bloc.add(
        KeyFormAddEvent(
          imagePath: 'test.webp',
          name: 'Name',
          birthday: DateTime.utc(2025),
          aid: 'F000000001',
          password: '1234',
        ),
      ),
      expect: () => const [KeyFormLoadInProgress(), KeyFormLoadOnFailure()],
    );

    blocTest<KeyFormBloc, KeyFormState>(
      'emits KeyFormLoadOnSuccess.',
      setUp: () {
        when(
          () => keyRepository.saveKey(
            name: 'Name',
            birthday: DateTime.utc(2025),
            aid: 'F000000001',
            password: '1234',
          ),
        ).thenAnswer(
          (_) async =>
              GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime.utc(2025)),
        );
        when(
          () => imageRepository.moveImageToAppDir('test.webp', 1),
        ).thenAnswer((_) => Future<void>.value());
      },
      build: KeyFormBloc.new,
      act: (bloc) => bloc.add(
        KeyFormAddEvent(
          imagePath: 'test.webp',
          name: 'Name',
          birthday: DateTime.utc(2025),
          aid: 'F000000001',
          password: '1234',
        ),
      ),
      expect: () => [
        const KeyFormLoadInProgress(),
        KeyFormLoadOnSuccess(
          GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime.utc(2025)),
        ),
      ],
      verify: (_) {
        final verifications = verifyInOrder([
          () => keyRepository.saveKey(
            name: 'Name',
            birthday: DateTime.utc(2025),
            aid: 'F000000001',
            password: '1234',
          ),
          () => imageRepository.moveImageToAppDir('test.webp', 1),
        ]);

        for (final verification in verifications) {
          verification.called(1);
        }
      },
    );

    blocTest<KeyFormBloc, KeyFormState>(
      'emits KeyFormLoadOnFailure when KeyStorageException is thrown.',
      setUp: () => when(
        () => keyRepository.saveKey(
          name: 'Name',
          birthday: DateTime.utc(2025),
          aid: 'F000000001',
          password: '1234',
        ),
      ).thenThrow(const KeyStorageException()),
      build: KeyFormBloc.new,
      act: (bloc) => bloc.add(
        KeyFormAddEvent(
          imagePath: 'test.webp',
          name: 'Name',
          birthday: DateTime.utc(2025),
          aid: 'F000000001',
          password: '1234',
        ),
      ),
      expect: () => const [KeyFormLoadInProgress(), KeyFormLoadOnFailure()],
      verify: (_) {
        verify(
          () => keyRepository.saveKey(
            name: 'Name',
            birthday: DateTime.utc(2025),
            aid: 'F000000001',
            password: '1234',
          ),
        );
        verifyNever(() => imageRepository.moveImageToAppDir('test.webp', 1));
      },
    );
  });

  group('KeyFormUpdateEvent', () {
    blocTest<KeyFormBloc, KeyFormState>(
      'emits KeyFormLoadOnSuccess.',
      setUp: () {
        when(
          () => keyRepository.updateKey(
            id: 1,
            name: 'Name',
            birthday: DateTime.utc(2025),
            aid: 'F000000001',
            password: '1234',
          ),
        ).thenAnswer(
          (_) async =>
              GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime.utc(2025)),
        );
        when(
          () => imageRepository.moveImageToAppDir('test.webp', 1),
        ).thenAnswer((_) => Future<void>.value());
      },
      build: KeyFormBloc.new,
      act: (bloc) => bloc.add(
        KeyFormUpdateEvent(
          id: 1,
          imagePath: 'test.webp',
          name: 'Name',
          birthday: DateTime.utc(2025),
          aid: 'F000000001',
          password: '1234',
        ),
      ),
      expect: () => [
        const KeyFormLoadInProgress(),
        KeyFormLoadOnSuccess(
          GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime.utc(2025)),
        ),
      ],
      verify: (_) {
        final verifications = verifyInOrder([
          () => keyRepository.updateKey(
            id: 1,
            name: 'Name',
            birthday: DateTime.utc(2025),
            aid: 'F000000001',
            password: '1234',
          ),
          () => imageRepository.moveImageToAppDir('test.webp', 1),
        ]);

        for (final verification in verifications) {
          verification.called(1);
        }
      },
    );

    blocTest<KeyFormBloc, KeyFormState>(
      'emits KeyFormLoadOnFailure when KeyStorageException is thrown.',
      setUp: () {
        when(
          () => keyRepository.updateKey(
            id: 1,
            name: 'Name',
            birthday: DateTime.utc(2025),
            aid: 'F000000001',
            password: '1234',
          ),
        ).thenThrow(const KeyStorageException());
      },
      build: KeyFormBloc.new,
      act: (bloc) => bloc.add(
        KeyFormUpdateEvent(
          id: 1,
          imagePath: 'test.webp',
          name: 'Name',
          birthday: DateTime.utc(2025),
          aid: 'F000000001',
          password: '1234',
        ),
      ),
      expect: () => const [KeyFormLoadInProgress(), KeyFormLoadOnFailure()],
      verify: (_) {
        verify(
          () => keyRepository.updateKey(
            id: 1,
            name: 'Name',
            birthday: DateTime.utc(2025),
            aid: 'F000000001',
            password: '1234',
          ),
        );
        verifyNever(() => imageRepository.moveImageToAppDir('test.webp', 1));
      },
    );
  });

  group('KeyFormDeleteEvent', () {
    blocTest<KeyFormBloc, KeyFormState>(
      'emits KeyFormDeleteOnSuccess.',
      setUp: () {
        when(
          () => keyRepository.deleteKey(1),
        ).thenAnswer((_) => Future<void>.value());
        when(
          () => imageRepository.deleteImage(1),
        ).thenAnswer((_) => Future<void>.value());
      },
      build: KeyFormBloc.new,
      act: (bloc) => bloc.add(const KeyFormDeleteEvent(1)),
      expect: () => const [KeyFormLoadInProgress(), KeyFormDeleteOnSuccess(1)],
      verify: (_) {
        final verifications = verifyInOrder([
          () => keyRepository.deleteKey(1),
          () => imageRepository.deleteImage(1),
        ]);

        for (final verification in verifications) {
          verification.called(1);
        }
      },
    );

    blocTest<KeyFormBloc, KeyFormState>(
      'emits KeyFormLoadOnFailure when KeyStorageException is thrown.',
      setUp: () => when(
        () => keyRepository.deleteKey(1),
      ).thenThrow(const KeyStorageException()),
      build: KeyFormBloc.new,
      act: (bloc) => bloc.add(const KeyFormDeleteEvent(1)),
      expect: () => const [KeyFormLoadInProgress(), KeyFormLoadOnFailure()],
      verify: (_) {
        verify(() => keyRepository.deleteKey(1));
        verifyNever(() => imageRepository.deleteImage(1));
      },
    );
  });
}
