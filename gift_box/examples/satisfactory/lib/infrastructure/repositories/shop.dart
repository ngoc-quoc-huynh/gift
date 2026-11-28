import 'dart:async';

import 'package:gift_box_satisfactory/domain/interfaces/shop.dart';
import 'package:gift_box_satisfactory/domain/models/ada_audio.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/infrastructure/dtos/shop/id.dart';
import 'package:gift_box_satisfactory/infrastructure/dtos/shop/item.dart';
import 'package:gift_box_satisfactory/static/resources/asset.dart';
import 'package:hive_ce/hive.dart';

final class LocalShopRepository implements ShopApi {
  const LocalShopRepository(this._box);

  final Box<bool> _box;

  @override
  FutureOr<List<ShopItemMeta>> loadMetas() => ShopItemKey.values
      .map(
        (id) => _rawItems[id]!.toMeta(
          isPurchased: _loadIsItemPurchased(id),
        ),
      )
      .toList(growable: false);

  @override
  FutureOr<ShopItem> loadItem(String id) =>
      _rawItems[ShopItemKey.byId(id)]!.toItem();

  @override
  Future<void> buyItem(String id) => _box.put(id, true);

  @override
  FutureOr<AdaAudio> loadAdaAudio(String id) =>
      _rawItems[ShopItemKey.byId(id)]!.audio;

  @override
  FutureOr<Set<ShopItemId>> loadPurchasedItemIds() => {
    for (final item in _rawItems.values)
      if (_box.containsKey(item.id)) ShopItemKey.byId(item.id).toDomain(),
  };

  @override
  Future<void> resetPurchasedItems() => _box.deleteAll(
    [
      ShopItemKey.darkMode.id,
      ShopItemKey.germanDrive.id,
      ShopItemKey.reset.id,
      ShopItemKey.musicTape.id,
    ],
  );

  static final _rawItems = <ShopItemKey, RawShopItem>{
    ShopItemKey.ada: RawShopItem(
      id: ShopItemKey.ada.id,
      price: 2,
      asset: Asset.ada,
      metaHeight: 50,
      height: 100,
      audio: const AdaAudio(
        Asset.adaAudio,
        [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 6000)),
        ],
      ),
    ),
    ShopItemKey.coffeeCup: RawShopItem(
      id: ShopItemKey.coffeeCup.id,
      price: 1,
      asset: Asset.coffeeCup,
      metaHeight: 100,
      height: 175,
      audio: const AdaAudio(
        Asset.coffeeCupAudio,
        [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 5500)),
          TranscriptSegment(Duration(milliseconds: 11000)),
        ],
      ),
    ),
    ShopItemKey.darkMode: RawShopItem(
      id: ShopItemKey.darkMode.id,
      price: 1,
      asset: Asset.darkMode,
      metaHeight: 100,
      height: 150,
      audio: const AdaAudio(
        Asset.darkModeAudio,
        [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 7000)),
        ],
      ),
    ),
    ShopItemKey.germanDrive: RawShopItem(
      id: ShopItemKey.germanDrive.id,
      price: 1,
      asset: Asset.germanDrive,
      metaHeight: 100,
      height: 175,
      audio: const AdaAudio(
        Asset.germanDriveAudio,
        [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 7600)),
        ],
      ),
    ),

    ShopItemKey.reset: RawShopItem(
      id: ShopItemKey.reset.id,
      price: 3,
      asset: Asset.reset,
      metaHeight: 100,
      height: 150,
      audio: const AdaAudio(
        Asset.resetAudio,
        [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 6500)),
        ],
      ),
    ),
    ShopItemKey.musicTape: RawShopItem(
      id: ShopItemKey.musicTape.id,
      price: 2,
      asset: Asset.musicTape,
      metaHeight: 85,
      height: 150,
      audio: const AdaAudio(
        Asset.musicTapeAudio,
        [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 6500)),
        ],
      ),
    ),
  };

  bool _loadIsItemPurchased(ShopItemKey key) => _box.get(key.id) ?? false;
}
