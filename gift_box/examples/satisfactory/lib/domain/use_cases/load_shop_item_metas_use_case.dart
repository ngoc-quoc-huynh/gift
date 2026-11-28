import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';

class LoadShopItemMetasUseCase {
  const LoadShopItemMetasUseCase(this._shopRepository);

  final ShopRepository _shopRepository;

  Future<List<ShopItemMeta>> call() => _shopRepository.loadMetas();
}
