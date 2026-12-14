import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';

class const LoadPurchasedItemsUseCase(final ShopRepository _shopRepository) {
  Future<Set<ShopItem>> call() => _shopRepository.loadPurchasedItems();
}
