import 'package:equatable/equatable.dart';

final class ShopItemMeta extends Equatable {
  const ShopItemMeta({
    required this.id,
    required this.price,
    required this.isPurchased,
  });

  final String id;
  final int price;
  final bool isPurchased;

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
