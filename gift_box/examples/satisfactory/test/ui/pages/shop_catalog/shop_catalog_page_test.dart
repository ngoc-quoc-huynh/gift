import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/coupon_balance.dart';
import 'package:gift_box_satisfactory/ui/blocs/coupon_balance/coupon_balance_cubit.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/shop_catalog_page.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/welcome_overlay_scope.dart';
import 'package:gift_box_satisfactory/ui/widgets/coupon_display.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../mocks.dart';

void main() {
  Future<void> pumpPage(WidgetTester tester, CouponBalanceState state) async {
    final cubit = MockCouponBalanceCubit();
    whenListen(
      cubit,
      const Stream<CouponBalanceState>.empty(),
      initialState: state,
    );
    final router = GoRouter(
      routes: [
        StatefulShellRoute(
          builder: (_, _, navigationShell) => navigationShell,
          navigatorContainerBuilder: (_, navigationShell, children) =>
              ShopCatalogPage(
                navigationShell: navigationShell,
                children: children,
              ),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(path: '/', builder: (_, _) => const SizedBox()),
              ],
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      TranslationProvider(
        child: BlocProvider<CouponBalanceCubit>.value(
          value: cubit,
          child: WelcomeOverlayScope(
            child: MaterialApp.router(routerConfig: router),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the coupon balance.', (tester) async {
    await pumpPage(
      tester,
      const CouponBalanceLoadOnSuccess(CouponBalance(4)),
    );

    expect(
      tester.widget<CouponDisplay>(find.bySubtype<CouponDisplay>()).amount,
      4,
    );
  });

  testWidgets('hides the coupon balance while it loads.', (tester) async {
    await pumpPage(tester, const CouponBalanceLoadInProgress());

    expect(find.bySubtype<CouponDisplay>(), findsNothing);
  });
}
