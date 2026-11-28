import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/static/resources/asset.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item_metas_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final loadShopItemMetas = MockLoadShopItemMetasUseCase();
  final buyShopItem = MockBuyShopItemUseCase();
  final resetPurchasedItems = MockResetPurchasedItemsUseCase();
  const ada = ShopItemMeta(
    id: 'ada',
    price: 2,
    asset: Asset.ada,
    height: 50,
    isPurchased: false,
  );

  ShopItemMetasCubit build() =>
      ShopItemMetasCubit(loadShopItemMetas, buyShopItem, resetPurchasedItems);

  tearDown(() {
    reset(loadShopItemMetas);
    reset(buyShopItem);
    reset(resetPurchasedItems);
  });

  blocTest<ShopItemMetasCubit, ShopItemMetasState>(
    'load emits the metas.',
    setUp: () => when(loadShopItemMetas.call).thenAnswer((_) async => [ada]),
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => const [
      ShopItemMetasLoadOnSuccess([ada]),
    ],
  );

  blocTest<ShopItemMetasCubit, ShopItemMetasState>(
    'buy marks the item as purchased.',
    setUp: () =>
        when(() => buyShopItem('ada')).thenAnswer((_) => Future.value()),
    build: build,
    seed: () => const ShopItemMetasLoadOnSuccess([ada]),
    act: (cubit) => cubit.buy('ada'),
    expect: () => [
      ShopItemMetasLoadOnSuccess([ada.copyWith(isPurchased: true)]),
    ],
    verify: (_) => verify(() => buyShopItem('ada')).called(1),
  );

  blocTest<ShopItemMetasCubit, ShopItemMetasState>(
    'buying reset resets the purchases and reloads.',
    setUp: () {
      when(() => buyShopItem('reset')).thenAnswer((_) => Future.value());
      when(resetPurchasedItems.call).thenAnswer((_) => Future.value());
      when(loadShopItemMetas.call).thenAnswer((_) async => [ada]);
    },
    build: build,
    act: (cubit) => cubit.buy('reset'),
    expect: () => const [
      ShopItemMetasLoadInProgress(),
      ShopItemMetasLoadOnSuccess([ada]),
    ],
    verify: (_) => verify(resetPurchasedItems.call).called(1),
  );
}
