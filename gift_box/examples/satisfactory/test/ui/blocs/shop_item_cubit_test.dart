import 'package:bloc_test/bloc_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/shop_exception.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/static/resources/asset.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final loadShopItem = MockLoadShopItemUseCase();
  const item = ShopItem(id: 'ada', price: 2, asset: Asset.ada, height: 100);

  blocTest<ShopItemCubit, ShopItemState>(
    'load emits the item.',
    setUp: () => when(() => loadShopItem('ada')).thenAnswer((_) async => item),
    build: () => ShopItemCubit(loadShopItem),
    act: (cubit) => cubit.load('ada'),
    expect: () => const [ShopItemLoadOnSuccess(item)],
  );

  blocTest<ShopItemCubit, ShopItemState>(
    'load emits ShopItemLoadOnFailure for an unknown item.',
    setUp: () => when(
      () => loadShopItem('unknown'),
    ).thenThrow(const ShopItemNotFoundException()),
    build: () => ShopItemCubit(loadShopItem),
    act: (cubit) => cubit.load('unknown'),
    expect: () => const [ShopItemLoadOnFailure()],
  );
}
