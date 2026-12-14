import 'package:gift_box_satisfactory/domain/exceptions/coupon_exception.dart';
import 'package:gift_box_satisfactory/domain/models/coupon_balance.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';

class const BuyShopItemUseCase(final ShopRepository _shopRepository) {
  /// Buys the item. The coupon balance is computed from the purchases, so this
  /// also charges the price. Buying the reset item instead removes every
  /// resettable purchase, which refunds its coupons.
  Future<void> call(ShopItem item) async {
    final purchasedItems = await _shopRepository.loadPurchasedItems();
    if (!CouponBalance.fromPurchases(purchasedItems).canAfford(item.price)) {
      throw const InsufficientCouponsException();
    }

    // The reset item is never saved: if the reset failed after saving it, the
    // item would stay purchased and could not be bought again.
    if (item == .reset) {
      await _shopRepository.removePurchases(
        ShopItem.values.where((item) => item.isResettable),
      );
    } else {
      await _shopRepository.buyItem(item);
    }
  }
}
