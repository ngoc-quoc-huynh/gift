import 'package:gift_box_satisfactory/domain/models/ada_audio.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';

abstract interface class ShopRepository {
  Future<void> buyItem(ShopItem item);

  Future<AdaAudio> loadAdaAudio(ShopItem item);

  Future<Set<ShopItem>> loadPurchasedItems();

  /// Emits the purchased items now and after every purchase or reset.
  Stream<Set<ShopItem>> watchPurchasedItems();

  Future<void> removePurchases(Iterable<ShopItem> items);
}
