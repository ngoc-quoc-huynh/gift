import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_shop_item_use_case.dart';

part 'shop_item_state.dart';

class ShopItemCubit extends Cubit<ShopItemState> {
  ShopItemCubit(this._loadShopItem) : super(const ShopItemLoadInProgress());

  final LoadShopItemUseCase _loadShopItem;

  Future<void> load(String id) async {
    try {
      final item = await _loadShopItem(id);
      if (!isClosed) {
        emit(ShopItemLoadOnSuccess(item));
      }
    } catch (error) {
      if (!isClosed) {
        emit(const ShopItemLoadOnFailure());
      }
      if (error is! AppException) {
        rethrow;
      }
    }
  }
}
