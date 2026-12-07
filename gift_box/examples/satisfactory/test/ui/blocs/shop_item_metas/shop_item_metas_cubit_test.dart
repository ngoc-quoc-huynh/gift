import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/shop_exception.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item_metas/shop_item_metas_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final watchShopItemMetas = MockWatchShopItemMetasUseCase();
  const ada = ShopItemMeta(
    id: ShopItemId.ada,
    price: 2,
    isPurchased: false,
  );

  ShopItemMetasCubit build() => ShopItemMetasCubit(watchShopItemMetas);

  tearDown(() => reset(watchShopItemMetas));

  blocTest<ShopItemMetasCubit, ShopItemMetasState>(
    'watch emits every list.',
    setUp: () => when(watchShopItemMetas.call).thenAnswer(
      (_) => Stream.fromIterable([
        [ada],
        [ada.copyWith(isPurchased: true)],
      ]),
    ),
    build: build,
    act: (cubit) => cubit.watch(),
    expect: () => [
      const ShopItemMetasLoadOnSuccess([ada]),
      ShopItemMetasLoadOnSuccess([ada.copyWith(isPurchased: true)]),
    ],
  );

  blocTest<ShopItemMetasCubit, ShopItemMetasState>(
    'watch emits ShopItemMetasLoadOnFailure on a storage error.',
    setUp: () => when(
      watchShopItemMetas.call,
    ).thenAnswer((_) => Stream.error(const ShopStorageException())),
    build: build,
    act: (cubit) => cubit.watch(),
    expect: () => const [ShopItemMetasLoadOnFailure()],
  );

  test(
    'watch emits ShopItemMetasLoadOnFailure and rethrows unexpected errors.',
    () async {
      when(
        watchShopItemMetas.call,
      ).thenAnswer((_) => Stream.error(StateError('bug')));
      final cubit = build();
      addTearDown(cubit.close);
      final errors = <Object>[];

      await runZonedGuarded(cubit.watch, (error, _) => errors.add(error));
      await pumpEventQueue();

      expect(cubit.state, const ShopItemMetasLoadOnFailure());
      expect(errors, [isA<StateError>()]);
    },
  );
}
