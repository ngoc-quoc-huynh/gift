part of 'coupon_balance_cubit.dart';

sealed class const CouponBalanceState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const CouponBalanceLoadInProgress() extends CouponBalanceState;

final class const CouponBalanceLoadOnSuccess(final CouponBalance balance)
    extends CouponBalanceState {
  @override
  List<Object?> get props => [balance];
}
