import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/coupon_balance/coupon_balance_cubit.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/welcome_overlay.dart';
import 'package:gift_box_satisfactory/ui/resources/sizes.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:gift_box_satisfactory/ui/widgets/coupon_display.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class const ShopCatalogPage({
  required final StatefulNavigationShell navigationShell,
  required final List<Widget> children,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final translations = context.t.pages.shopCatalog;
    return WelcomeOverlay(
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(
            onPressed: () => context.pop(),
          ),
          title: Text(translations.appBar),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings),
              tooltip: translations.settingsTooltip,
              onPressed: () => context.pushRoute(.settings),
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) => navigationShell.goBranch(
            index,
            initialLocation: navigationShell.currentIndex == index,
          ),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.local_offer_outlined),
              selectedIcon: const Icon(Icons.local_offer_rounded),
              label: translations.navigationBar.specials,
              tooltip: translations.navigationBar.specials,
            ),
            NavigationDestination(
              icon: const Icon(Icons.palette_outlined),
              selectedIcon: const Icon(Icons.palette_rounded),
              label: translations.navigationBar.customizer,
              tooltip: translations.navigationBar.customizer,
            ),
            NavigationDestination(
              icon: const Icon(Icons.local_cafe_outlined),
              selectedIcon: const Icon(Icons.local_cafe_rounded),
              label: translations.navigationBar.equipment,
              tooltip: translations.navigationBar.equipment,
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Sizes.horizontalPadding,
              ),
              child: Align(
                alignment: Alignment.topRight,
                child: BlocBuilder<CouponBalanceCubit, CouponBalanceState>(
                  builder: (context, state) => switch (state) {
                    CouponBalanceLoadOnSuccess(:final balance) =>
                      CouponDisplay.animated(amount: balance.amount),
                    CouponBalanceLoadInProgress() => const SizedBox.shrink(),
                  },
                ),
              ),
            ),
            Expanded(
              child: children[navigationShell.currentIndex],
            ),
          ],
        ),
      ),
    );
  }
}
