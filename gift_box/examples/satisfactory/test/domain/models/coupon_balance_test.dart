import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/coupon_balance.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';

void main() {
  test('canAfford is true when the balance covers the price.', () {
    const balance = CouponBalance(3);

    expect(balance.canAfford(2), isTrue);
    expect(balance.canAfford(3), isTrue);
    expect(balance.canAfford(4), isFalse);
  });

  test('fromPurchases subtracts the price of every purchased item.', () {
    expect(
      CouponBalance.fromPurchases(const [ShopItem.ada, ShopItem.coffeeCup]),
      const CouponBalance(7),
    );
  });

  test('fromPurchases is the initial balance without purchases.', () {
    expect(CouponBalance.fromPurchases(const []), const CouponBalance(10));
  });
}
