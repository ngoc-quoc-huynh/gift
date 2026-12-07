import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/use_cases/buy_shop_item_use_case.dart';

part 'shop_item_purchase_state.dart';

class ShopItemPurchaseCubit(final BuyShopItemUseCase _buyShopItem)
    extends Cubit<ShopItemPurchaseState> {
  this : super(const ShopItemPurchaseInitial());

  Future<void> buy(ShopItemId id) async {
    _reset();
    try {
      await _buyShopItem(id);
      if (!isClosed) {
        emit(const ShopItemPurchaseOnSuccess());
      }
    } on AppException {
      if (!isClosed) {
        emit(const ShopItemPurchaseOnFailure());
      }
    }
  }

  /// Equal states are dropped, so a repeated result needs a state in between.
  void _reset() {
    if (state is! ShopItemPurchaseInitial) {
      emit(const ShopItemPurchaseInitial());
    }
  }
}
