import 'package:equatable/equatable.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';

final class const ShopItem({
  required final ShopItemId id,
  required final int price,
}) extends Equatable {
  @override
  List<Object?> get props => [
    id,
    price,
  ];
}
