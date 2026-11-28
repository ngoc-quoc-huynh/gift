import 'package:gift_box_satisfactory/domain/models/ada_audio.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';

abstract interface class ShopRepository {
  const ShopRepository();

  Future<List<ShopItemMeta>> loadMetas();

  Future<ShopItem> loadItem(String id);

  Future<void> buyItem(String id);

  Future<AdaAudio> loadAdaAudio(String id);

  Future<Set<ShopItemId>> loadPurchasedItemIds();

  Future<void> resetPurchasedItems();
}
