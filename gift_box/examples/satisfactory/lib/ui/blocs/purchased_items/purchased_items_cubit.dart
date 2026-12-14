import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/use_cases/watch_purchased_items_use_case.dart';

part 'purchased_items_state.dart';

class PurchasedItemsCubit(
  final WatchPurchasedItemsUseCase _watchPurchasedItems,
) extends Cubit<PurchasedItemsState> {
  this : super(const PurchasedItemsLoadInProgress());

  StreamSubscription<Set<ShopItem>>? _subscription;

  Future<void> watch() async {
    await _subscription?.cancel();
    _subscription = _watchPurchasedItems().listen(
      (items) => emit(PurchasedItemsLoadOnSuccess(items)),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
