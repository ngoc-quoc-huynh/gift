import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/domain/use_cases/buy_shop_item_use_case.dart';

part 'shop_item_purchase_state.dart';

class ShopItemPurchaseCubit extends Cubit<ShopItemPurchaseState> {
  ShopItemPurchaseCubit(this._buyShopItem)
    : super(const ShopItemPurchaseInitial());

  final BuyShopItemUseCase _buyShopItem;

  Future<void> buy(String id) async {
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
