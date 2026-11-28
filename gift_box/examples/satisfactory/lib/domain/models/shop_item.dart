import 'package:equatable/equatable.dart';
import 'package:gift_box_satisfactory/static/resources/asset.dart';

final class ShopItem extends Equatable {
  const ShopItem({
    required this.id,
    required this.price,
    required this.asset,
    required this.height,
  });

  final String id;
  final int price;
  final Asset asset;
  final double height;

  @override
  List<Object?> get props => [
    id,
    price,
    asset,
    height,
  ];
}
