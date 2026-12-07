import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/coupon_exception.dart';
import 'package:gift_box_satisfactory/domain/exceptions/shop_exception.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/domain/use_cases/buy_shop_item_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final shopRepository = MockShopRepository();
  final buyShopItem = BuyShopItemUseCase(shopRepository);

  void stubItem(String id, int price) => when(
    () => shopRepository.loadItem(id),
  ).thenAnswer((_) async => ShopItem(id: id, price: price));

  // The initial balance is 10.
  void stubSpentCoupons(int amount) =>
      when(
        shopRepository.watchMetas,
      ).thenAnswer(
        (_) => Stream.value([
          ShopItemMeta(
            id: 'coffee-cup',
            price: amount,
            isPurchased: true,
          ),
        ]),
      );

  setUp(() {
    when(
      () => shopRepository.buyItem(any()),
    ).thenAnswer((_) => Future<void>.value());
    when(
      shopRepository.resetPurchasedItems,
    ).thenAnswer((_) => Future<void>.value());
  });

  tearDown(() => reset(shopRepository));

  test('buys a normal item that costs the whole balance.', () async {
    stubItem('ada', 2);
    stubSpentCoupons(8);

    await buyShopItem('ada');

    verify(() => shopRepository.buyItem('ada')).called(1);
    verifyNever(shopRepository.resetPurchasedItems);
  });

  test(
    'throws InsufficientCouponsException without buying when the balance '
    'is too low.',
    () async {
      stubItem('ada', 2);
      stubSpentCoupons(9);

      await expectLater(
        buyShopItem('ada'),
        throwsA(isA<InsufficientCouponsException>()),
      );

      verifyNever(() => shopRepository.buyItem(any()));
    },
  );

  test('resets the purchases without saving the reset item.', () async {
    stubItem('reset', 3);
    stubSpentCoupons(6);

    await buyShopItem('reset');

    verify(shopRepository.resetPurchasedItems).called(1);
    verifyNever(() => shopRepository.buyItem(any()));
  });

  test('keeps the reset item buyable when the reset fails.', () async {
    stubItem('reset', 3);
    stubSpentCoupons(6);
    when(
      shopRepository.resetPurchasedItems,
    ).thenThrow(const ShopStorageException());

    await expectLater(
      buyShopItem('reset'),
      throwsA(isA<ShopStorageException>()),
    );

    verifyNever(() => shopRepository.buyItem(any()));
  });
}
