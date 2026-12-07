import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/shop_exception.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item/shop_item_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final loadShopItem = MockLoadShopItemUseCase();
  const item = ShopItem(id: ShopItemId.ada, price: 2);

  When<Future<ShopItem>> whenLoadShopItem(ShopItemId id) =>
      when(() => loadShopItem(id));

  tearDown(() => reset(loadShopItem));

  blocTest<ShopItemCubit, ShopItemState>(
    'load emits the item.',
    setUp: () => whenLoadShopItem(ShopItemId.ada).thenAnswer((_) async => item),
    build: () => ShopItemCubit(loadShopItem),
    act: (cubit) => cubit.load(ShopItemId.ada),
    expect: () => const [ShopItemLoadOnSuccess(item)],
  );

  blocTest<ShopItemCubit, ShopItemState>(
    'load emits ShopItemLoadOnFailure when loading fails.',
    setUp: () => whenLoadShopItem(
      ShopItemId.ada,
    ).thenThrow(const ShopStorageException()),
    build: () => ShopItemCubit(loadShopItem),
    act: (cubit) => cubit.load(ShopItemId.ada),
    expect: () => const [ShopItemLoadOnFailure()],
  );

  test(
    'load emits ShopItemLoadOnFailure and rethrows an unexpected error.',
    () async {
      whenLoadShopItem(ShopItemId.ada).thenThrow(StateError('broken'));
      final cubit = ShopItemCubit(loadShopItem);
      addTearDown(cubit.close);

      await expectLater(cubit.load(ShopItemId.ada), throwsStateError);
      expect(cubit.state, const ShopItemLoadOnFailure());
    },
  );

  test('load emits nothing when the item arrives after close.', () async {
    final loaded = Completer<ShopItem>();
    whenLoadShopItem(ShopItemId.ada).thenAnswer((_) => loaded.future);
    final cubit = ShopItemCubit(loadShopItem);

    final load = cubit.load(ShopItemId.ada);
    await cubit.close();
    loaded.complete(item);

    await expectLater(load, completes);
  });

  test('load emits nothing when the failure arrives after close.', () async {
    final loaded = Completer<ShopItem>();
    whenLoadShopItem(ShopItemId.ada).thenAnswer((_) => loaded.future);
    final cubit = ShopItemCubit(loadShopItem);

    final load = cubit.load(ShopItemId.ada);
    await cubit.close();
    loaded.completeError(const ShopStorageException());

    await expectLater(load, completes);
  });
}
