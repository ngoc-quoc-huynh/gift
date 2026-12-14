part of 'purchased_items_cubit.dart';

sealed class const PurchasedItemsState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const PurchasedItemsLoadInProgress() extends PurchasedItemsState;

final class const PurchasedItemsLoadOnSuccess(final Set<ShopItem> items)
    extends PurchasedItemsState {
  @override
  List<Object?> get props => [items];
}
