part of 'shop_item_purchase_cubit.dart';

sealed class const ShopItemPurchaseState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const ShopItemPurchaseInitial() extends ShopItemPurchaseState;

final class const ShopItemPurchaseInProgress() extends ShopItemPurchaseState;

final class const ShopItemPurchaseOnSuccess() extends ShopItemPurchaseState;

final class const ShopItemPurchaseOnFailure() extends ShopItemPurchaseState;
