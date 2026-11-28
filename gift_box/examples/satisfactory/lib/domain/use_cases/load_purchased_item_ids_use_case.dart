import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';

class LoadPurchasedItemIdsUseCase {
  const LoadPurchasedItemIdsUseCase(this._shopRepository);

  final ShopRepository _shopRepository;

  Future<Set<ShopItemId>> call() => _shopRepository.loadPurchasedItemIds();
}
