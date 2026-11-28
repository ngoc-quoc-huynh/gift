import 'dart:async';

import 'package:gift_box_satisfactory/domain/models/ada_audio.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';
import 'package:gift_box_satisfactory/infrastructure/dtos/shop_item_dto.dart';
import 'package:gift_box_satisfactory/infrastructure/dtos/shop_item_id_dto.dart';
import 'package:gift_box_satisfactory/static/resources/asset.dart';
import 'package:hive_ce/hive.dart';

final class HiveShopRepository implements ShopRepository {
  const HiveShopRepository(this._box);

  final Box<bool> _box;

  @override
  FutureOr<List<ShopItemMeta>> loadMetas() => ShopItemIdDto.values
      .map(
        (id) => _rawItems[id]!.toMeta(
          isPurchased: _loadIsItemPurchased(id),
        ),
      )
      .toList(growable: false);

  @override
  FutureOr<ShopItem> loadItem(String id) =>
      _rawItems[ShopItemIdDto.byId(id)]!.toItem();

  @override
  Future<void> buyItem(String id) => _box.put(id, true);

  @override
  FutureOr<AdaAudio> loadAdaAudio(String id) =>
      _rawItems[ShopItemIdDto.byId(id)]!.audio;

  @override
  FutureOr<Set<ShopItemId>> loadPurchasedItemIds() => {
    for (final item in _rawItems.values)
      if (_box.containsKey(item.id)) ShopItemIdDto.byId(item.id).toDomain(),
  };

  @override
  Future<void> resetPurchasedItems() => _box.deleteAll(
    [
      ShopItemIdDto.darkMode.id,
      ShopItemIdDto.germanDrive.id,
      ShopItemIdDto.reset.id,
      ShopItemIdDto.musicTape.id,
    ],
  );

  static final _rawItems = <ShopItemIdDto, ShopItemDto>{
    ShopItemIdDto.ada: ShopItemDto(
      id: ShopItemIdDto.ada.id,
      price: 2,
      asset: Asset.ada,
      metaHeight: 50,
      height: 100,
      audio: AdaAudio(
        Asset.adaAudio(),
        const [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 6000)),
        ],
      ),
    ),
    ShopItemIdDto.coffeeCup: ShopItemDto(
      id: ShopItemIdDto.coffeeCup.id,
      price: 1,
      asset: Asset.coffeeCup,
      metaHeight: 100,
      height: 175,
      audio: AdaAudio(
        Asset.coffeeCupAudio(),
        const [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 5500)),
          TranscriptSegment(Duration(milliseconds: 11000)),
        ],
      ),
    ),
    ShopItemIdDto.darkMode: ShopItemDto(
      id: ShopItemIdDto.darkMode.id,
      price: 1,
      asset: Asset.darkMode,
      metaHeight: 100,
      height: 150,
      audio: AdaAudio(
        Asset.darkModeAudio(),
        const [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 7000)),
        ],
      ),
    ),
    ShopItemIdDto.germanDrive: ShopItemDto(
      id: ShopItemIdDto.germanDrive.id,
      price: 1,
      asset: Asset.germanDrive,
      metaHeight: 100,
      height: 175,
      audio: AdaAudio(
        Asset.germanDriveAudio(),
        const [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 7600)),
        ],
      ),
    ),

    ShopItemIdDto.reset: ShopItemDto(
      id: ShopItemIdDto.reset.id,
      price: 3,
      asset: Asset.reset,
      metaHeight: 100,
      height: 150,
      audio: AdaAudio(
        Asset.resetAudio(),
        const [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 6500)),
        ],
      ),
    ),
    ShopItemIdDto.musicTape: ShopItemDto(
      id: ShopItemIdDto.musicTape.id,
      price: 2,
      asset: Asset.musicTape,
      metaHeight: 85,
      height: 150,
      audio: AdaAudio(
        Asset.musicTapeAudio(),
        const [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 6500)),
        ],
      ),
    ),
  };

  bool _loadIsItemPurchased(ShopItemIdDto key) => _box.get(key.id) ?? false;
}
