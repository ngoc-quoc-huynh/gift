import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/coupon_balance.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';

void main() {
  test('canAfford is true when the balance covers the price.', () {
    const balance = CouponBalance(3);

    expect(balance.canAfford(2), isTrue);
    expect(balance.canAfford(3), isTrue);
    expect(balance.canAfford(4), isFalse);
  });

  test('fromPurchases subtracts the price of every purchased item.', () {
    final balance = CouponBalance.fromPurchases(const [
      ShopItemMeta(id: ShopItemId.ada, price: 2, isPurchased: true),
      ShopItemMeta(id: ShopItemId.coffeeCup, price: 1, isPurchased: true),
      ShopItemMeta(id: ShopItemId.darkMode, price: 4, isPurchased: false),
    ]);

    expect(balance, const CouponBalance(7));
  });

  test('fromPurchases is the initial balance without purchases.', () {
    expect(
      CouponBalance.fromPurchases(const [
        ShopItemMeta(id: ShopItemId.ada, price: 2, isPurchased: false),
      ]),
      const CouponBalance(10),
    );
  });
}
