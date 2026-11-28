import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_purchased_item_ids_use_case.dart';

part 'purchased_items_state.dart';

class PurchasedItemsCubit extends Cubit<PurchasedItemsState> {
  PurchasedItemsCubit(this._loadPurchasedItemIds)
    : super(const PurchasedItemsLoadInProgress());

  final LoadPurchasedItemIdsUseCase _loadPurchasedItemIds;

  Future<void> load() async =>
      emit(PurchasedItemsLoadOnSuccess(await _loadPurchasedItemIds()));
}
