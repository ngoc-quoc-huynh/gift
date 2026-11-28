import 'package:equatable/equatable.dart';

final class ShopItem extends Equatable {
  const ShopItem({
    required this.id,
    required this.price,
  });

  final String id;
  final int price;

  @override
  List<Object?> get props => [
    id,
    price,
  ];
}
