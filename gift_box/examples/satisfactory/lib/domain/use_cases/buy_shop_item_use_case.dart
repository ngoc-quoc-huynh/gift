import 'package:gift_box_satisfactory/domain/exceptions/coupon_exception.dart';
import 'package:gift_box_satisfactory/domain/models/coupon_balance.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';

class const BuyShopItemUseCase(final ShopRepository _shopRepository) {
  /// Buys the item. The coupon balance is computed from the purchases, so this
  /// also charges the price. Buying the reset item instead resets all purchases
  /// except Ada and the coffee cup, which refunds their coupons.
  Future<void> call(String id) async {
    final ShopItem(:price) = await _shopRepository.loadItem(id);
    final metas = await _shopRepository.watchMetas().first;
    if (!CouponBalance.fromPurchases(metas).canAfford(price)) {
      throw const InsufficientCouponsException();
    }

    // The reset item is never saved: if the reset failed after saving it, the
    // item would stay purchased and could not be bought again.
    if (ShopItemId.byId(id) == .reset) {
      await _shopRepository.resetPurchasedItems();
    } else {
      await _shopRepository.buyItem(id);
    }
  }
}
