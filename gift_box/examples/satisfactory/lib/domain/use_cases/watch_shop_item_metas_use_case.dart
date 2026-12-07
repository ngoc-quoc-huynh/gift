import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';

class const WatchShopItemMetasUseCase(final ShopRepository _shopRepository) {
  Stream<List<ShopItemMeta>> call() => _shopRepository.watchMetas();
}
