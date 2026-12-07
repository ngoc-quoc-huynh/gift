import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/coupon_balance.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/domain/use_cases/watch_coupon_balance_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('emits the balance for every purchase change.', () {
    final shopRepository = MockShopRepository();
    when(shopRepository.watchMetas).thenAnswer(
      (_) => Stream.fromIterable(const [
        [ShopItemMeta(id: ShopItemId.ada, price: 2, isPurchased: false)],
        [ShopItemMeta(id: ShopItemId.ada, price: 2, isPurchased: true)],
      ]),
    );

    expect(
      WatchCouponBalanceUseCase(shopRepository)(),
      emitsInOrder([const CouponBalance(10), const CouponBalance(8)]),
    );
  });
}
