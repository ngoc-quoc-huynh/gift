import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';

class const LoadShopItemUseCase(final ShopRepository _shopRepository) {
  Future<ShopItem> call(String id) => _shopRepository.loadItem(id);
}
