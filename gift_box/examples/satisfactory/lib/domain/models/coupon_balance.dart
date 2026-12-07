import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';

final class const CouponBalance(final int amount) extends Equatable {
  /// The initial balance minus the price of every purchased item.
  factory fromPurchases(Iterable<ShopItemMeta> metas) => CouponBalance(
    _initialAmount -
        metas.where((meta) => meta.isPurchased).map((meta) => meta.price).sum,
  );

  static const _initialAmount = 10;

  bool canAfford(int price) => amount >= price;

  @override
  List<Object?> get props => [amount];
}
