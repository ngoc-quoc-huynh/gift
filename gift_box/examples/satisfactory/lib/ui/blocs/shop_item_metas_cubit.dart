import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/domain/use_cases/buy_shop_item_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_shop_item_metas_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/reset_purchased_items_use_case.dart';

part 'shop_item_metas_state.dart';

class ShopItemMetasCubit extends Cubit<ShopItemMetasState> {
  ShopItemMetasCubit(
    this._loadShopItemMetas,
    this._buyShopItem,
    this._resetPurchasedItems,
  ) : super(const ShopItemMetasLoadInProgress());

  final LoadShopItemMetasUseCase _loadShopItemMetas;
  final BuyShopItemUseCase _buyShopItem;
  final ResetPurchasedItemsUseCase _resetPurchasedItems;

  Future<void> load() async =>
      emit(ShopItemMetasLoadOnSuccess(await _loadShopItemMetas()));

  Future<void> buy(String id) async {
    if (state case ShopItemMetasLoadOnSuccess(:final metas)) {
      unawaited(_buyShopItem(id));
      final newMetas = List.of(metas);
      final index = newMetas.indexWhere((meta) => meta.id == id);

      if (index != -1) {
        newMetas[index] = newMetas[index].copyWith(isPurchased: true);
        emit(ShopItemMetasLoadOnSuccess(newMetas));
      }
    }

    if (ShopItemId.byId(id) == ShopItemId.reset) {
      emit(const ShopItemMetasLoadInProgress());
      await _resetPurchasedItems();
      await load();
    }
  }
}
