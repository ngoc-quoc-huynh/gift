import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_shop_item_use_case.dart';

part 'shop_item_state.dart';

class ShopItemCubit(final LoadShopItemUseCase _loadShopItem)
    extends Cubit<ShopItemState> {
  this : super(const ShopItemLoadInProgress());

  Future<void> load(ShopItemId id) async {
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
