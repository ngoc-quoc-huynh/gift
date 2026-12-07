part of 'shop_item_purchase_cubit.dart';

@immutable
sealed class ShopItemPurchaseState extends Equatable {
  const ShopItemPurchaseState();

  @override
  List<Object?> get props => [];
}

final class ShopItemPurchaseInitial extends ShopItemPurchaseState {
  const ShopItemPurchaseInitial();
}

final class ShopItemPurchaseOnSuccess extends ShopItemPurchaseState {
  const ShopItemPurchaseOnSuccess();
}

final class ShopItemPurchaseOnFailure extends ShopItemPurchaseState {
  const ShopItemPurchaseOnFailure();
}
