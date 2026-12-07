import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/shop_exception.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item_purchase/shop_item_purchase_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final buyShopItem = MockBuyShopItemUseCase();

  ShopItemPurchaseCubit build() => ShopItemPurchaseCubit(buyShopItem);

  tearDown(() => reset(buyShopItem));

  test(
    'initial state is ShopItemPurchaseInitial.',
    () => expect(build().state, const ShopItemPurchaseInitial()),
  );

  blocTest<ShopItemPurchaseCubit, ShopItemPurchaseState>(
    'buy emits ShopItemPurchaseOnSuccess when the purchase is saved.',
    setUp: () =>
        when(() => buyShopItem(ShopItemId.ada))
            .thenAnswer((_) => Future<void>.value()),
    build: build,
    act: (cubit) => cubit.buy(ShopItemId.ada),
    expect: () => const [ShopItemPurchaseOnSuccess()],
    verify: (_) => verify(() => buyShopItem(ShopItemId.ada)).called(1),
  );

  blocTest<ShopItemPurchaseCubit, ShopItemPurchaseState>(
    'buy emits ShopItemPurchaseOnFailure when the purchase cannot be saved.',
    setUp: () =>
        when(() => buyShopItem(ShopItemId.ada))
            .thenThrow(const ShopStorageException()),
    build: build,
    act: (cubit) => cubit.buy(ShopItemId.ada),
    expect: () => const [ShopItemPurchaseOnFailure()],
  );

  blocTest<ShopItemPurchaseCubit, ShopItemPurchaseState>(
    'buy emits a repeated failure again.',
    setUp: () =>
        when(() => buyShopItem(ShopItemId.ada))
            .thenThrow(const ShopStorageException()),
    build: build,
    seed: () => const ShopItemPurchaseOnFailure(),
    act: (cubit) => cubit.buy(ShopItemId.ada),
    expect: () => const [
      ShopItemPurchaseInitial(),
      ShopItemPurchaseOnFailure(),
    ],
  );

  test('buy does not emit after the cubit is closed.', () async {
    final completer = Completer<void>();
    when(() => buyShopItem(ShopItemId.ada)).thenAnswer((_) => completer.future);
    final cubit = build();

    final purchase = cubit.buy(ShopItemId.ada);
    await cubit.close();
    completer.complete();

    await expectLater(purchase, completes);
  });

  test('buy does not emit a failure after the cubit is closed.', () async {
    final completer = Completer<void>();
    when(() => buyShopItem(ShopItemId.ada)).thenAnswer((_) => completer.future);
    final cubit = build();

    final purchase = cubit.buy(ShopItemId.ada);
    await cubit.close();
    completer.completeError(const ShopStorageException());

    await expectLater(purchase, completes);
  });
}
