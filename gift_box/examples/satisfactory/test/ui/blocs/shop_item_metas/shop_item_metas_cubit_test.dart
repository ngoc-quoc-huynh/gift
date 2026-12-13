import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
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
  const purchasedAda = ShopItemMeta(
    id: ShopItemId.ada,
    price: 2,
    isPurchased: true,
  );

  tearDown(() => reset(watchShopItemMetas));

  blocTest<ShopItemMetasCubit, ShopItemMetasState>(
    'watch emits every list.',
    setUp: () => when(watchShopItemMetas.call).thenAnswer(
      (_) => Stream.fromIterable([
        [ada],
        [purchasedAda],
      ]),
    ),
    build: () => ShopItemMetasCubit(watchShopItemMetas),
    act: (cubit) => cubit.watch(),
    expect: () => const [
      ShopItemMetasLoadOnSuccess([ada]),
      ShopItemMetasLoadOnSuccess([purchasedAda]),
    ],
  );
}
