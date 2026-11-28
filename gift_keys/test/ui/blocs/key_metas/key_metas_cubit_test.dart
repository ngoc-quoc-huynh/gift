import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/ui/blocs/key_metas/key_metas_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final watchKeyMetas = MockWatchKeyMetasUseCase();
  final resetKeys = MockResetKeysUseCase();
  final loadImage = MockLoadImageUseCase();
  final meta = GiftKeyMeta(id: 1, name: 'A', birthday: .utc(2025));

  KeyMetasCubit build() => KeyMetasCubit(watchKeyMetas, resetKeys, loadImage);

  tearDown(() {
    reset(watchKeyMetas);
    reset(resetKeys);
  });

  test(
    'initial state is KeyMetasLoadInProgress.',
    () => expect(build().state, const KeyMetasLoadInProgress()),
  );

  group('watch', () {
    blocTest<KeyMetasCubit, KeyMetasState>(
      'emits KeyMetasLoadOnSuccess for every list.',
      setUp: () =>
          when(
            watchKeyMetas.call,
          ).thenAnswer(
            (_) => Stream.fromIterable([
              [],
              [meta],
            ]),
          ),
      build: build,
      act: (cubit) => cubit.watch(),
      expect: () => [
        const KeyMetasLoadOnSuccess([]),
        KeyMetasLoadOnSuccess([meta]),
      ],
    );

    blocTest<KeyMetasCubit, KeyMetasState>(
      'emits KeyMetasLoadOnFailure.',
      setUp: () => when(
        watchKeyMetas.call,
      ).thenAnswer((_) => Stream.error(const KeyStorageException())),
      build: build,
      act: (cubit) => cubit.watch(),
      expect: () => const [KeyMetasLoadOnFailure()],
    );

    test(
      'emits KeyMetasLoadOnFailure and rethrows unexpected errors.',
      () async {
        when(watchKeyMetas.call).thenAnswer((_) => Stream.error(TypeError()));
        final cubit = build();
        addTearDown(cubit.close);
        final errors = <Object>[];

        await runZonedGuarded(cubit.watch, (error, _) => errors.add(error));
        await pumpEventQueue();

        expect(cubit.state, const KeyMetasLoadOnFailure());
        expect(errors, [isA<TypeError>()]);
      },
    );
  });

  group('reset', () {
    blocTest<KeyMetasCubit, KeyMetasState>(
      'emits KeyMetasResetOnSuccess even without keys.',
      setUp: () => when(resetKeys.call).thenAnswer((_) => Future<void>.value()),
      build: build,
      seed: () => const KeyMetasLoadOnSuccess([]),
      act: (cubit) => cubit.reset(),
      expect: () => const [KeyMetasResetOnSuccess([])],
      verify: (_) => verify(resetKeys.call).called(1),
    );

    blocTest<KeyMetasCubit, KeyMetasState>(
      'emits KeyMetasResetOnFailure.',
      setUp: () => when(resetKeys.call).thenThrow(const KeyStorageException()),
      build: build,
      seed: () => KeyMetasLoadOnSuccess([meta]),
      act: (cubit) => cubit.reset(),
      expect: () => [
        KeyMetasResetOnFailure([meta]),
      ],
    );
  });

  blocTest<KeyMetasCubit, KeyMetasState>(
    'reset failure keeps the list the stream emitted last.',
    setUp: () {
      final controller = StreamController<List<GiftKeyMeta>>();
      addTearDown(controller.close);
      when(watchKeyMetas.call).thenAnswer((_) => controller.stream);
      when(resetKeys.call).thenAnswer((_) async {
        controller.add([]);
        await Future<void>.delayed(.zero);
        throw const KeyStorageException();
      });
    },
    build: build,
    seed: () => KeyMetasLoadOnSuccess([meta]),
    act: (cubit) async {
      await cubit.watch();
      await cubit.reset();
    },
    expect: () => const [KeyMetasLoadOnSuccess([]), KeyMetasResetOnFailure([])],
  );

  test('image returns the image of the key.', () {
    final file = MemoryFileSystem().file('1.webp');
    when(() => loadImage(1)).thenReturn(file);

    expect(build().image(1), file);
  });
}
