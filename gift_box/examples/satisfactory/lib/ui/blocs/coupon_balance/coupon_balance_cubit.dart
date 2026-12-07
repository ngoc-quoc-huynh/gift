import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/domain/models/coupon_balance.dart';
import 'package:gift_box_satisfactory/domain/use_cases/watch_coupon_balance_use_case.dart';

part 'coupon_balance_state.dart';

class CouponBalanceCubit(
  final WatchCouponBalanceUseCase _watchCouponBalance,
) extends Cubit<CouponBalanceState> {
  this : super(const CouponBalanceLoadInProgress());

  StreamSubscription<CouponBalance>? _subscription;

  Future<void> watch() async {
    await _subscription?.cancel();
    _subscription = _watchCouponBalance().listen(
      (balance) => emit(CouponBalanceLoadOnSuccess(balance)),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
