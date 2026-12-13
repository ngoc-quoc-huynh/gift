import 'package:gift_box_satisfactory/domain/models/ada_audio.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';

abstract interface class ShopRepository {
  /// Emits the catalog now and after every purchase or reset.
  Stream<List<ShopItemMeta>> watchMetas();

  Future<ShopItem> loadItem(ShopItemId id);

  Future<void> buyItem(ShopItemId id);

  Future<AdaAudio> loadAdaAudio(ShopItemId id);

  Future<Set<ShopItemId>> loadPurchasedItemIds();

  /// Emits the purchased ids now and after every purchase or reset.
  Stream<Set<ShopItemId>> watchPurchasedItemIds();

  Future<void> removePurchases(Iterable<ShopItemId> ids);
}
