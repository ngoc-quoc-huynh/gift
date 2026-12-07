import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/use_cases/watch_purchased_item_ids_use_case.dart';

part 'purchased_items_state.dart';

class PurchasedItemsCubit extends Cubit<PurchasedItemsState> {
  PurchasedItemsCubit(this._watchPurchasedItemIds)
    : super(const PurchasedItemsLoadInProgress());

  final WatchPurchasedItemIdsUseCase _watchPurchasedItemIds;
  StreamSubscription<Set<ShopItemId>>? _subscription;

  Future<void> watch() async {
    await _subscription?.cancel();
    _subscription = _watchPurchasedItemIds().listen(
      (ids) => emit(PurchasedItemsLoadOnSuccess(ids)),
      onError: (Object error, StackTrace stackTrace) {
        emit(const PurchasedItemsLoadOnFailure());
        if (error is! AppException) {
          Error.throwWithStackTrace(error, stackTrace);
        }
      },
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
