import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';

class BuyShopItemUseCase {
  const BuyShopItemUseCase(this._shopRepository);

  final ShopRepository _shopRepository;

  Future<void> call(String id) => _shopRepository.buyItem(id);
}
