import 'package:equatable/equatable.dart';
import 'package:gift_box_satisfactory/domain/models/ada_audio.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/static/resources/asset.dart';

final class ShopItemDto extends Equatable {
  const ShopItemDto({
    required this.id,
    required this.price,
    required this.asset,
    required this.metaHeight,
    required this.height,
    required this.audio,
  });

  final String id;
  final int price;
  final Asset asset;
  final double metaHeight;
  final double height;
  final AdaAudio audio;

  ShopItemMeta toMeta({required bool isPurchased}) => ShopItemMeta(
    id: id,
    price: price,
    asset: asset,
    height: metaHeight,
    isPurchased: isPurchased,
  );

  ShopItem toItem() => ShopItem(
    id: id,
    price: price,
    asset: asset,
    height: height,
  );

  @override
  List<Object?> get props => [
    id,
    price,
    asset,
    metaHeight,
    height,
    audio,
  ];
}
