import 'package:equatable/equatable.dart';

final class const ShopItemMeta({
  required final String id,
  required final int price,
  required final bool isPurchased,
}) extends Equatable {
  ShopItemMeta copyWith({
    String? id,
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
