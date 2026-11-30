import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/image_exception.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/ui/blocs/key_form/key_form_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final addKey = MockAddKeyUseCase();
  final updateKey = MockUpdateKeyUseCase();
  final deleteKey = MockDeleteKeyUseCase();
  final birthday = DateTime.utc(2025);
  final meta = GiftKeyMetaWithImage(
    meta: GiftKeyMeta(id: 1, name: 'Name', birthday: birthday),
    image: MemoryFileSystem().file('1.webp'),
  );

  KeyFormCubit build() => KeyFormCubit(addKey, updateKey, deleteKey);

  Future<GiftKeyMetaWithImage> addKeyCall() => addKey(
    imagePath: 'test.webp',
    name: 'Name',
    birthday: birthday,
    aid: 'F000000001',
    password: '1234',
  );

  Future<GiftKeyMetaWithImage> updateKeyCall() => updateKey(
    id: 1,
    imagePath: 'test.webp',
    name: 'Name',
    birthday: birthday,
    aid: 'F000000001',
    password: '1234',
  );

  Future<void> submitAdd(KeyFormCubit cubit) => cubit.add(
    imagePath: 'test.webp',
    name: 'Name',
    birthday: birthday,
    aid: 'F000000001',
    password: '1234',
  );

  Future<void> submitUpdate(KeyFormCubit cubit) => cubit.update(
    id: 1,
    imagePath: 'test.webp',
    name: 'Name',
    birthday: birthday,
    aid: 'F000000001',
    password: '1234',
  );

  tearDown(() {
    reset(addKey);
    reset(updateKey);
    reset(deleteKey);
  });

  test(
    'initial state is KeyFormInitial.',
    () => expect(build().state, const KeyFormInitial()),
  );

  group('add', () {
    blocTest<KeyFormCubit, KeyFormState>(
      'emits KeyFormLoadInProgress, then KeyFormLoadOnSuccess.',
      setUp: () => when(addKeyCall).thenAnswer((_) async => meta),
      build: build,
      act: submitAdd,
      expect: () => [const KeyFormLoadInProgress(), KeyFormLoadOnSuccess(meta)],
    );

    blocTest<KeyFormCubit, KeyFormState>(
      'emits KeyFormLoadOnFailure when the image cannot be stored.',
      setUp: () => when(addKeyCall).thenThrow(const ImageStorageException()),
      build: build,
      act: submitAdd,
      expect: () => const [KeyFormLoadInProgress(), KeyFormLoadOnFailure()],
    );

    blocTest<KeyFormCubit, KeyFormState>(
      'emits nothing and adds no key while loading.',
      build: build,
      seed: () => const KeyFormLoadInProgress(),
      act: submitAdd,
      expect: () => const <KeyFormState>[],
      verify: (_) => verifyNever(addKeyCall),
    );

    blocTest<KeyFormCubit, KeyFormState>(
      'emits KeyFormLoadOnFailure and rethrows errors that are not '
      'AppExceptions.',
      setUp: () => when(addKeyCall).thenThrow(StateError('bug')),
      build: build,
      act: submitAdd,
      expect: () => const [KeyFormLoadInProgress(), KeyFormLoadOnFailure()],
      errors: () => [isA<StateError>()],
    );

    test('emits nothing when the result arrives after close.', () async {
      final completer = Completer<GiftKeyMetaWithImage>();
      when(addKeyCall).thenAnswer((_) => completer.future);
      final cubit = build();

      final result = submitAdd(cubit);
      await cubit.close();
      completer.complete(meta);

      await result;
      expect(cubit.state, const KeyFormLoadInProgress());
    });

    test('emits nothing when the failure arrives after close.', () async {
      final completer = Completer<GiftKeyMetaWithImage>();
      when(addKeyCall).thenAnswer((_) => completer.future);
      final cubit = build();

      final result = submitAdd(cubit);
      await cubit.close();
      completer.completeError(const ImageStorageException());

      await result;
      expect(cubit.state, const KeyFormLoadInProgress());
    });
  });

  group('update', () {
    blocTest<KeyFormCubit, KeyFormState>(
      'emits KeyFormLoadInProgress, then KeyFormLoadOnSuccess.',
      setUp: () => when(updateKeyCall).thenAnswer((_) async => meta),
      build: build,
      act: submitUpdate,
      expect: () => [const KeyFormLoadInProgress(), KeyFormLoadOnSuccess(meta)],
    );

    blocTest<KeyFormCubit, KeyFormState>(
      'emits KeyFormLoadOnFailure when the key cannot be stored.',
      setUp: () => when(updateKeyCall).thenThrow(const KeyStorageException()),
      build: build,
      act: submitUpdate,
      expect: () => const [KeyFormLoadInProgress(), KeyFormLoadOnFailure()],
    );
  });

  group('delete', () {
    blocTest<KeyFormCubit, KeyFormState>(
      'emits KeyFormLoadInProgress, then KeyFormDeleteOnSuccess.',
      setUp: () =>
          when(() => deleteKey(1)).thenAnswer((_) => Future<void>.value()),
      build: build,
      act: (cubit) => cubit.delete(1),
      expect: () => const [KeyFormLoadInProgress(), KeyFormDeleteOnSuccess()],
      verify: (_) => verify(() => deleteKey(1)).called(1),
    );

    blocTest<KeyFormCubit, KeyFormState>(
      'emits KeyFormLoadOnFailure when the key cannot be deleted.',
      setUp: () =>
          when(() => deleteKey(1)).thenThrow(const KeyStorageException()),
      build: build,
      act: (cubit) => cubit.delete(1),
      expect: () => const [KeyFormLoadInProgress(), KeyFormLoadOnFailure()],
    );
  });
}
