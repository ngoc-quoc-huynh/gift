import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';

class const WatchPurchasedItemsUseCase(final ShopRepository _shopRepository) {
  Stream<Set<ShopItem>> call() => _shopRepository.watchPurchasedItems();
}
