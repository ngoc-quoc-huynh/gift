import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';

class WatchPurchasedItemIdsUseCase {
  const WatchPurchasedItemIdsUseCase(this._shopRepository);

  final ShopRepository _shopRepository;

  Stream<Set<ShopItemId>> call() => _shopRepository.watchPurchasedItemIds();
}
