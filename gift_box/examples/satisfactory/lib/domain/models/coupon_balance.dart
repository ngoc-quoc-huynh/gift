import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';

final class const CouponBalance(final int amount) extends Equatable {
  /// The initial balance minus the price of every purchased item.
  factory fromPurchases(Iterable<ShopItem> items) =>
      CouponBalance(_initialAmount - items.map((item) => item.price).sum);

  static const _initialAmount = 10;

  bool canAfford(int price) => amount >= price;

  @override
  List<Object?> get props => [amount];
}
