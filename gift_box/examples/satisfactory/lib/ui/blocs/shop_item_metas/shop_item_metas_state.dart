part of 'shop_item_metas_cubit.dart';

sealed class const ShopItemMetasState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const ShopItemMetasLoadInProgress() extends ShopItemMetasState;

final class const ShopItemMetasLoadOnSuccess(final List<ShopItemMeta> metas)
    extends ShopItemMetasState {
  @override
  List<Object?> get props => [metas];
}

final class const ShopItemMetasLoadOnFailure() extends ShopItemMetasState;
