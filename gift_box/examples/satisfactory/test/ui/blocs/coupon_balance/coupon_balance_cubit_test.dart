import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/coupon_balance.dart';
import 'package:gift_box_satisfactory/ui/blocs/coupon_balance/coupon_balance_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final watchCouponBalance = MockWatchCouponBalanceUseCase();
  const balance = CouponBalance(6);
  const chargedBalance = CouponBalance(4);

  tearDown(() => reset(watchCouponBalance));

  blocTest<CouponBalanceCubit, CouponBalanceState>(
    'watch emits every balance change.',
    setUp: () => when(watchCouponBalance.call).thenAnswer(
      (_) => Stream.fromIterable(const [balance, chargedBalance]),
    ),
    build: () => CouponBalanceCubit(watchCouponBalance),
    act: (cubit) => cubit.watch(),
    expect: () => const [
      CouponBalanceLoadOnSuccess(balance),
      CouponBalanceLoadOnSuccess(chargedBalance),
    ],
  );
}
