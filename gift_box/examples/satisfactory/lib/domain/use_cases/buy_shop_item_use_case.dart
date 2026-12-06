import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';

class BuyShopItemUseCase {
  const BuyShopItemUseCase(this._shopRepository);

  final ShopRepository _shopRepository;

  /// Buys the item. Buying the reset item also resets other purchases.
  Future<void> call(String id) async {
    await _shopRepository.buyItem(id);
    if (ShopItemId.byId(id) == ShopItemId.reset) {
      await _shopRepository.resetPurchasedItems();
    }
  }
}
