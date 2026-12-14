import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/coupon_exception.dart';
import 'package:gift_box_satisfactory/domain/exceptions/shop_exception.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/use_cases/buy_shop_item_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final shopRepository = MockShopRepository();
  final buyShopItem = BuyShopItemUseCase(shopRepository);

  void stubPurchases(Set<ShopItem> items) => when(
    shopRepository.loadPurchasedItems,
  ).thenAnswer((_) async => items);

  setUpAll(() => registerFallbackValue(ShopItem.ada));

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
    stubPurchases({
      for (final item in ShopItem.values)
        if (item != ShopItem.ada) item,
    });

    await buyShopItem(ShopItem.ada);

    verify(() => shopRepository.buyItem(ShopItem.ada)).called(1);
    verifyNever(() => shopRepository.removePurchases(any()));
  });

  test(
    'throws InsufficientCouponsException without buying when the balance '
    'is too low.',
    () async {
      stubPurchases(ShopItem.values.toSet());

      await expectLater(
        buyShopItem(ShopItem.ada),
        throwsA(isA<InsufficientCouponsException>()),
      );

      verifyNever(() => shopRepository.buyItem(any()));
    },
  );

  test('resets the purchases without saving the reset item.', () async {
    stubPurchases({ShopItem.darkMode});

    await buyShopItem(ShopItem.reset);

    verify(
      () => shopRepository.removePurchases([
        ShopItem.darkMode,
        ShopItem.germanDrive,
        ShopItem.reset,
        ShopItem.musicTape,
      ]),
    ).called(1);
    verifyNever(() => shopRepository.buyItem(any()));
  });

  test('keeps the reset item buyable when the reset fails.', () async {
    stubPurchases({ShopItem.darkMode});
    when(
      () => shopRepository.removePurchases(any()),
    ).thenThrow(const ShopStorageException());

    await expectLater(
      buyShopItem(ShopItem.reset),
      throwsA(isA<ShopStorageException>()),
    );

    verifyNever(() => shopRepository.buyItem(any()));
  });
}
