part of 'shop_item_cubit.dart';

@immutable
sealed class ShopItemState extends Equatable {
  const ShopItemState();

  @override
  List<Object?> get props => [];
}

final class ShopItemLoadInProgress extends ShopItemState {
  const ShopItemLoadInProgress();
}

final class ShopItemLoadOnSuccess extends ShopItemState {
  const ShopItemLoadOnSuccess(this.item);

  final ShopItem item;

  @override
  List<Object?> get props => [item];
}

final class ShopItemLoadOnFailure extends ShopItemState {
  const ShopItemLoadOnFailure();
}
