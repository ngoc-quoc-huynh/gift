import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/coupon_exception.dart';
import 'package:gift_box_satisfactory/domain/exceptions/shop_exception.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/domain/use_cases/buy_shop_item_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final shopRepository = MockShopRepository();
  final buyShopItem = BuyShopItemUseCase(shopRepository);

  void stubItem(ShopItemId id, int price) => when(
    () => shopRepository.loadItem(id),
  ).thenAnswer((_) async => ShopItem(id: id, price: price));

  // The initial balance is 10.
  void stubSpentCoupons(int amount) =>
      when(
        shopRepository.watchMetas,
      ).thenAnswer(
        (_) => Stream.value([
          ShopItemMeta(
            id: ShopItemId.coffeeCup,
            price: amount,
            isPurchased: true,
          ),
        ]),
      );

  setUpAll(() => registerFallbackValue(ShopItemId.ada));

  setUp(() {
    when(
      () => shopRepository.buyItem(any()),
    ).thenAnswer((_) => Future<void>.value());
    when(
      () => shopRepository.removePurchases(any()),
    ).thenAnswer((_) => Future<void>.value());
  });

  tearDown(() => reset(shopRepository));

  test('buys a normal item that costs the whole balance.', () async {
    stubItem(ShopItemId.ada, 2);
    stubSpentCoupons(8);

    await buyShopItem(ShopItemId.ada);

    verify(() => shopRepository.buyItem(ShopItemId.ada)).called(1);
    verifyNever(() => shopRepository.removePurchases(any()));
  });

  test(
    'throws InsufficientCouponsException without buying when the balance '
    'is too low.',
    () async {
      stubItem(ShopItemId.ada, 2);
      stubSpentCoupons(9);

      await expectLater(
        buyShopItem(ShopItemId.ada),
        throwsA(isA<InsufficientCouponsException>()),
      );

      verifyNever(() => shopRepository.buyItem(any()));
    },
  );

  test('resets the purchases without saving the reset item.', () async {
    stubItem(ShopItemId.reset, 3);
    stubSpentCoupons(6);

    await buyShopItem(ShopItemId.reset);

    verify(
      () => shopRepository.removePurchases([
        ShopItemId.darkMode,
        ShopItemId.germanDrive,
        ShopItemId.reset,
        ShopItemId.musicTape,
      ]),
    ).called(1);
    verifyNever(() => shopRepository.buyItem(any()));
  });

  test('keeps the reset item buyable when the reset fails.', () async {
    stubItem(ShopItemId.reset, 3);
    stubSpentCoupons(6);
    when(
      () => shopRepository.removePurchases(any()),
    ).thenThrow(const ShopStorageException());

    await expectLater(
      buyShopItem(ShopItemId.reset),
      throwsA(isA<ShopStorageException>()),
    );

    verifyNever(() => shopRepository.buyItem(any()));
  });
}
