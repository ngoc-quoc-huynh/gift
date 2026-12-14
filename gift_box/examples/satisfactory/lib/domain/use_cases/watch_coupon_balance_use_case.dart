import 'package:gift_box_satisfactory/domain/models/coupon_balance.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';

class const WatchCouponBalanceUseCase(final ShopRepository _shopRepository) {
  Stream<CouponBalance> call() =>
      _shopRepository.watchPurchasedItems().map(CouponBalance.fromPurchases);
}
