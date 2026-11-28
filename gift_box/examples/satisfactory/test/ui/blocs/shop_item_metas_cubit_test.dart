import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/shop_exception.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item_metas_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final watchShopItemMetas = MockWatchShopItemMetasUseCase();
  final buyShopItem = MockBuyShopItemUseCase();
  final resetPurchasedItems = MockResetPurchasedItemsUseCase();
  const ada = ShopItemMeta(
    id: 'ada',
    price: 2,
    isPurchased: false,
  );

  ShopItemMetasCubit build() =>
      ShopItemMetasCubit(watchShopItemMetas, buyShopItem, resetPurchasedItems);

  setUp(() {
    when(() => buyShopItem(any())).thenAnswer((_) => Future<void>.value());
    when(resetPurchasedItems.call).thenAnswer((_) => Future<void>.value());
  });

  tearDown(() {
    reset(watchShopItemMetas);
    reset(buyShopItem);
    reset(resetPurchasedItems);
  });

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
    'buy buys the item without resetting.',
    build: build,
    act: (cubit) => cubit.buy('ada'),
    verify: (_) {
      verify(() => buyShopItem('ada')).called(1);
      verifyNever(resetPurchasedItems.call);
    },
  );

  blocTest<ShopItemMetasCubit, ShopItemMetasState>(
    'buying reset also resets the purchases.',
    build: build,
    act: (cubit) => cubit.buy('reset'),
    verify: (_) {
      verify(() => buyShopItem('reset')).called(1);
      verify(resetPurchasedItems.call).called(1);
    },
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

  test('buy returns false when the purchase cannot be saved.', () async {
    when(() => buyShopItem('ada')).thenThrow(const ShopStorageException());
    final cubit = build();
    addTearDown(cubit.close);

    expect(await cubit.buy('ada'), isFalse);
  });

  test('buy returns true when the purchase is saved.', () async {
    final cubit = build();
    addTearDown(cubit.close);

    expect(await cubit.buy('ada'), isTrue);
  });
}
