part of 'purchased_items_cubit.dart';

sealed class const PurchasedItemsState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const PurchasedItemsLoadInProgress() extends PurchasedItemsState;

final class const PurchasedItemsLoadOnSuccess(final Set<ShopItemId> ids)
    extends PurchasedItemsState {
  @override
  List<Object?> get props => [ids];
}

final class const PurchasedItemsLoadOnFailure() extends PurchasedItemsState;
