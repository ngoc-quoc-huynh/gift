import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';

class ResetPurchasedItemsUseCase {
  const ResetPurchasedItemsUseCase(this._shopRepository);

  final ShopRepository _shopRepository;

  Future<void> call() => _shopRepository.resetPurchasedItems();
}
