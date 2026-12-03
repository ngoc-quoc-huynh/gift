import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/image_exception.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/ui/blocs/key_editor/key_editor_cubit.dart';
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

  KeyEditorCubit build() => KeyEditorCubit(addKey, updateKey, deleteKey);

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

  Future<void> submitAdd(KeyEditorCubit cubit) => cubit.add(
    imagePath: 'test.webp',
    name: 'Name',
    birthday: birthday,
    aid: 'F000000001',
    password: '1234',
  );

  Future<void> submitUpdate(KeyEditorCubit cubit) => cubit.update(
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
    'initial state is KeyEditorInitial.',
    () => expect(build().state, const KeyEditorInitial()),
  );

  group('add', () {
    blocTest<KeyEditorCubit, KeyEditorState>(
      'emits KeyEditorLoadInProgress, then KeyEditorLoadOnSuccess.',
      setUp: () => when(addKeyCall).thenAnswer((_) async => meta),
      build: build,
      act: submitAdd,
      expect: () => [
        const KeyEditorLoadInProgress(),
        KeyEditorLoadOnSuccess(meta),
      ],
    );

    blocTest<KeyEditorCubit, KeyEditorState>(
      'emits KeyEditorLoadOnFailure when the image cannot be stored.',
      setUp: () => when(addKeyCall).thenThrow(const ImageStorageException()),
      build: build,
      act: submitAdd,
      expect: () => const [KeyEditorLoadInProgress(), KeyEditorLoadOnFailure()],
    );

    blocTest<KeyEditorCubit, KeyEditorState>(
      'emits nothing and adds no key while loading.',
      build: build,
      seed: () => const KeyEditorLoadInProgress(),
      act: submitAdd,
      expect: () => const <KeyEditorState>[],
      verify: (_) => verifyNever(addKeyCall),
    );

    blocTest<KeyEditorCubit, KeyEditorState>(
      'emits KeyEditorLoadOnFailure and rethrows errors that are not '
      'AppExceptions.',
      setUp: () => when(addKeyCall).thenThrow(StateError('bug')),
      build: build,
      act: submitAdd,
      expect: () => const [KeyEditorLoadInProgress(), KeyEditorLoadOnFailure()],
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
      expect(cubit.state, const KeyEditorLoadInProgress());
    });

    test('emits nothing when the failure arrives after close.', () async {
      final completer = Completer<GiftKeyMetaWithImage>();
      when(addKeyCall).thenAnswer((_) => completer.future);
      final cubit = build();

      final result = submitAdd(cubit);
      await cubit.close();
      completer.completeError(const ImageStorageException());

      await result;
      expect(cubit.state, const KeyEditorLoadInProgress());
    });
  });

  group('update', () {
    blocTest<KeyEditorCubit, KeyEditorState>(
      'emits KeyEditorLoadInProgress, then KeyEditorLoadOnSuccess.',
      setUp: () => when(updateKeyCall).thenAnswer((_) async => meta),
      build: build,
      act: submitUpdate,
      expect: () => [
        const KeyEditorLoadInProgress(),
        KeyEditorLoadOnSuccess(meta),
      ],
    );

    blocTest<KeyEditorCubit, KeyEditorState>(
      'emits KeyEditorLoadOnFailure when the key cannot be stored.',
      setUp: () => when(updateKeyCall).thenThrow(const KeyStorageException()),
      build: build,
      act: submitUpdate,
      expect: () => const [KeyEditorLoadInProgress(), KeyEditorLoadOnFailure()],
    );
  });

  group('delete', () {
    blocTest<KeyEditorCubit, KeyEditorState>(
      'emits KeyEditorLoadInProgress, then KeyEditorDeleteOnSuccess.',
      setUp: () =>
          when(() => deleteKey(1)).thenAnswer((_) => Future<void>.value()),
      build: build,
      act: (cubit) => cubit.delete(1),
      expect: () => const [
        KeyEditorLoadInProgress(),
        KeyEditorDeleteOnSuccess(),
      ],
      verify: (_) => verify(() => deleteKey(1)).called(1),
    );

    blocTest<KeyEditorCubit, KeyEditorState>(
      'emits KeyEditorLoadOnFailure when the key cannot be deleted.',
      setUp: () =>
          when(() => deleteKey(1)).thenThrow(const KeyStorageException()),
      build: build,
      act: (cubit) => cubit.delete(1),
      expect: () => const [KeyEditorLoadInProgress(), KeyEditorLoadOnFailure()],
    );
  });
}
