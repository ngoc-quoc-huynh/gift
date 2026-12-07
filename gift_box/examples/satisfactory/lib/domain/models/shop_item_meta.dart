import 'package:equatable/equatable.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';

final class const ShopItemMeta({
  required final ShopItemId id,
  required final int price,
  required final bool isPurchased,
}) extends Equatable {
  ShopItemMeta copyWith({
    ShopItemId? id,
    int? price,
    bool? isPurchased,
  }) => ShopItemMeta(
    id: id ?? this.id,
    price: price ?? this.price,
    isPurchased: isPurchased ?? this.isPurchased,
  );

  @override
  List<Object?> get props => [
    id,
    price,
    isPurchased,
  ];
}
