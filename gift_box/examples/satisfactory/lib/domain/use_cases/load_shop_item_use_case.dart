import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';

class const LoadShopItemUseCase(final ShopRepository _shopRepository) {
  Future<ShopItem> call(ShopItemId id) => _shopRepository.loadItem(id);
}
