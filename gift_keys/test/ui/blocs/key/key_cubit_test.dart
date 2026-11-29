import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/gift_key_with_image.dart';
import 'package:gift_keys/ui/blocs/key/key_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final loadKey = MockLoadKeyUseCase();
  final image = MemoryFileSystem().file('1.webp');
  final giftKey = GiftKeyWithImage(
    giftKey: GiftKey(
      id: 1,
      name: 'Name',
      birthday: .utc(2025),
      aid: 'F000000001',
      password: '1234',
    ),
    image: image,
  );
  final reloadedKey = GiftKeyWithImage(
    giftKey: GiftKey(
      id: 1,
      name: 'New',
      birthday: .utc(2025),
      aid: 'F000000002',
      password: '5678',
    ),
    image: image,
  );

  tearDown(() => reset(loadKey));

  test(
    'initial state is KeyLoadInProgress.',
    () => expect(KeyCubit(loadKey).state, const KeyLoadInProgress()),
  );

  group('load', () {
    blocTest<KeyCubit, KeyState>(
      'emits KeyLoadOnSuccess.',
      setUp: () => when(() => loadKey(1)).thenAnswer((_) async => giftKey),
      build: () => KeyCubit(loadKey),
      act: (cubit) => cubit.load(1),
      expect: () => [KeyLoadOnSuccess(giftKey)],
    );

    blocTest<KeyCubit, KeyState>(
      'emits KeyLoadOnFailure when the key cannot be loaded.',
      setUp: () =>
          when(() => loadKey(1)).thenThrow(const KeyNotFoundException()),
      build: () => KeyCubit(loadKey),
      act: (cubit) => cubit.load(1),
      expect: () => const [KeyLoadOnFailure()],
    );

    blocTest<KeyCubit, KeyState>(
      'emits the reloaded key without KeyLoadInProgress.',
      setUp: () => when(() => loadKey(1)).thenAnswer((_) async => reloadedKey),
      build: () => KeyCubit(loadKey),
      seed: () => KeyLoadOnSuccess(giftKey),
      act: (cubit) => cubit.load(1),
      expect: () => [KeyLoadOnSuccess(reloadedKey)],
    );

    blocTest<KeyCubit, KeyState>(
      'emits KeyLoadOnFailure when the reload fails.',
      setUp: () =>
          when(() => loadKey(1)).thenThrow(const KeyNotFoundException()),
      build: () => KeyCubit(loadKey),
      seed: () => KeyLoadOnSuccess(giftKey),
      act: (cubit) => cubit.load(1),
      expect: () => const [KeyLoadOnFailure()],
    );

    test('ignores the loaded key after close.', () async {
      final loaded = Completer<GiftKeyWithImage>();
      when(() => loadKey(1)).thenAnswer((_) => loaded.future);
      final cubit = KeyCubit(loadKey);

      final load = cubit.load(1);
      await cubit.close();
      loaded.complete(giftKey);

      await expectLater(load, completes);
      expect(cubit.state, const KeyLoadInProgress());
    });

    test('ignores a failure after close.', () async {
      final loaded = Completer<GiftKeyWithImage>();
      when(() => loadKey(1)).thenAnswer((_) => loaded.future);
      final cubit = KeyCubit(loadKey);

      final load = cubit.load(1);
      await cubit.close();
      loaded.completeError(const KeyNotFoundException());

      await expectLater(load, completes);
      expect(cubit.state, const KeyLoadInProgress());
    });
  });
}
