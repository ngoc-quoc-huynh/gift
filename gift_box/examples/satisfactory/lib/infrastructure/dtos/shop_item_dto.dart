import 'package:equatable/equatable.dart';
import 'package:gift_box_satisfactory/domain/models/ada_audio.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';

final class ShopItemDto extends Equatable {
  const ShopItemDto({
    required this.id,
    required this.price,
    required this.audio,
  });

  final String id;
  final int price;
  final AdaAudio audio;

  ShopItemMeta toMeta({required bool isPurchased}) => ShopItemMeta(
    id: id,
    price: price,
    isPurchased: isPurchased,
  );

  ShopItem toItem() => ShopItem(
    id: id,
    price: price,
  );

  @override
  List<Object?> get props => [
    id,
    price,
    audio,
  ];
}
