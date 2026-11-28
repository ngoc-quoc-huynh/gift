import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/domain/use_cases/buy_shop_item_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/reset_purchased_items_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/watch_shop_item_metas_use_case.dart';

part 'shop_item_metas_state.dart';

class ShopItemMetasCubit extends Cubit<ShopItemMetasState> {
  ShopItemMetasCubit(
    this._watchShopItemMetas,
    this._buyShopItem,
    this._resetPurchasedItems,
  ) : super(const ShopItemMetasLoadInProgress());

  final WatchShopItemMetasUseCase _watchShopItemMetas;
  final BuyShopItemUseCase _buyShopItem;
  final ResetPurchasedItemsUseCase _resetPurchasedItems;
  StreamSubscription<List<ShopItemMeta>>? _subscription;

  Future<void> watch() async {
    await _subscription?.cancel();
    _subscription = _watchShopItemMetas().listen(
      (metas) => emit(ShopItemMetasLoadOnSuccess(metas)),
      onError: (Object error, StackTrace stackTrace) {
        if (error is! AppException) {
          addError(error, stackTrace);
        }
        emit(const ShopItemMetasLoadOnFailure());
      },
    );
  }

  /// Buys the item. Buying the reset item also resets other purchases.
  Future<void> buy(String id) async {
    await _buyShopItem(id);
    if (ShopItemId.byId(id) == ShopItemId.reset) {
      await _resetPurchasedItems();
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
