import 'package:equatable/equatable.dart';

final class const ShopItem({
  required final String id,
  required final int price,
}) extends Equatable {
  @override
  List<Object?> get props => [
    id,
    price,
  ];
}
