import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/coupon_balance.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/use_cases/watch_coupon_balance_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('emits the balance for every purchase change.', () {
    final shopRepository = MockShopRepository();
    when(shopRepository.watchPurchasedItems).thenAnswer(
      (_) => Stream.fromIterable(const [
        {},
        {ShopItem.ada},
      ]),
    );

    expect(
      WatchCouponBalanceUseCase(shopRepository).call(),
      emitsInOrder([const CouponBalance(10), const CouponBalance(8)]),
    );
  });
}
