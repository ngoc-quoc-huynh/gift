import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/ui/blocs/key_metas/key_metas_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final watchKeyMetas = MockWatchKeyMetasUseCase();
  final meta = GiftKeyMetaWithImage(
    meta: GiftKeyMeta(id: 1, name: 'A', birthday: .utc(2025)),
    image: MemoryFileSystem().file('1.webp'),
  );

  KeyMetasCubit build() => KeyMetasCubit(watchKeyMetas);
  When<Stream<List<GiftKeyMetaWithImage>>> whenWatch() =>
      when(watchKeyMetas.call);

  tearDown(() => reset(watchKeyMetas));

  test(
    'initial state is KeyMetasLoadInProgress.',
    () => expect(build().state, const KeyMetasLoadInProgress()),
  );

  group('watch', () {
    blocTest<KeyMetasCubit, KeyMetasState>(
      'emits KeyMetasLoadOnSuccess for every list.',
      setUp: () => whenWatch().thenAnswer(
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
      'emits KeyMetasLoadOnFailure when the key storage fails.',
      setUp: () => whenWatch().thenAnswer(
        (_) => Stream.error(const KeyStorageException()),
      ),
      build: build,
      act: (cubit) => cubit.watch(),
      expect: () => const [KeyMetasLoadOnFailure()],
    );

    test(
      'emits KeyMetasLoadOnFailure and rethrows unexpected errors.',
      () async {
        whenWatch().thenAnswer((_) => Stream.error(TypeError()));
        final cubit = build();
        addTearDown(cubit.close);
        final errors = <Object>[];

        await runZonedGuarded(cubit.watch, (error, _) => errors.add(error));
        await pumpEventQueue();

        expect(cubit.state, const KeyMetasLoadOnFailure());
        expect(errors, [isA<TypeError>()]);
      },
    );

    test('close cancels the subscription.', () async {
      final metas = StreamController<List<GiftKeyMetaWithImage>>();
      addTearDown(metas.close);
      whenWatch().thenAnswer((_) => metas.stream);
      final cubit = build();
      await cubit.watch();

      await cubit.close();

      expect(metas.hasListener, isFalse);
    });
  });
}
