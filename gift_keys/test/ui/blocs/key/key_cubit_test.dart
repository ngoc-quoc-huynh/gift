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

  KeyCubit build() => KeyCubit(loadKey);
  When<Future<GiftKeyWithImage>> whenLoad() => when(() => loadKey(1));

  tearDown(() => reset(loadKey));

  test(
    'initial state is KeyLoadInProgress.',
    () => expect(build().state, const KeyLoadInProgress()),
  );

  group('load', () {
    blocTest<KeyCubit, KeyState>(
      'emits KeyLoadOnSuccess with the loaded key.',
      setUp: () => whenLoad().thenAnswer((_) async => giftKey),
      build: build,
      act: (cubit) => cubit.load(1),
      expect: () => [KeyLoadOnSuccess(giftKey)],
    );

    blocTest<KeyCubit, KeyState>(
      'emits KeyLoadOnFailure when the key cannot be loaded.',
      setUp: () => whenLoad().thenThrow(const KeyNotFoundException()),
      build: build,
      act: (cubit) => cubit.load(1),
      expect: () => const [KeyLoadOnFailure()],
    );

    blocTest<KeyCubit, KeyState>(
      'keeps the loaded key while it reloads.',
      setUp: () => whenLoad().thenAnswer((_) async => giftKey),
      build: build,
      seed: () => KeyLoadOnSuccess(giftKey),
      act: (cubit) => cubit.load(1),
      expect: () => [KeyReloadInProgress(giftKey), KeyLoadOnSuccess(giftKey)],
    );

    blocTest<KeyCubit, KeyState>(
      'emits KeyLoadOnFailure when a reload fails.',
      setUp: () => whenLoad().thenThrow(const KeyNotFoundException()),
      build: build,
      seed: () => KeyLoadOnSuccess(giftKey),
      act: (cubit) => cubit.load(1),
      expect: () => [KeyReloadInProgress(giftKey), const KeyLoadOnFailure()],
    );

    blocTest<KeyCubit, KeyState>(
      'emits KeyLoadOnFailure and rethrows errors that are not AppExceptions.',
      setUp: () => whenLoad().thenThrow(StateError('bug')),
      build: build,
      act: (cubit) => cubit.load(1),
      expect: () => const [KeyLoadOnFailure()],
      errors: () => [isA<StateError>()],
    );

    blocTest<KeyCubit, KeyState>(
      'emits KeyLoadOnFailure and rethrows when a reload fails with an error '
      'that is not an AppException.',
      setUp: () => whenLoad().thenThrow(StateError('bug')),
      build: build,
      seed: () => KeyLoadOnSuccess(giftKey),
      act: (cubit) => cubit.load(1),
      expect: () => [KeyReloadInProgress(giftKey), const KeyLoadOnFailure()],
      errors: () => [isA<StateError>()],
    );

    test('emits nothing when the result arrives after close.', () async {
      final loaded = Completer<GiftKeyWithImage>();
      whenLoad().thenAnswer((_) => loaded.future);
      final cubit = build();

      final load = cubit.load(1);
      await cubit.close();
      loaded.complete(giftKey);

      await load;
      expect(cubit.state, const KeyLoadInProgress());
    });

    test('emits nothing when the failure arrives after close.', () async {
      final loaded = Completer<GiftKeyWithImage>();
      whenLoad().thenAnswer((_) => loaded.future);
      final cubit = build();

      final load = cubit.load(1);
      await cubit.close();
      loaded.completeError(const KeyNotFoundException());

      await load;
      expect(cubit.state, const KeyLoadInProgress());
    });
  });
}
