part of 'shop_item_cubit.dart';

sealed class const ShopItemState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const ShopItemLoadInProgress() extends ShopItemState;

final class const ShopItemLoadOnSuccess(final ShopItem item)
    extends ShopItemState {
  @override
  List<Object?> get props => [item];
}

final class const ShopItemLoadOnFailure() extends ShopItemState;
