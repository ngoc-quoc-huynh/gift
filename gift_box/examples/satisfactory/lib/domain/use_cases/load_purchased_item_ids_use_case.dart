import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';

class const LoadPurchasedItemIdsUseCase(final ShopRepository _shopRepository) {
  Future<Set<ShopItemId>> call() => _shopRepository.loadPurchasedItemIds();
}
