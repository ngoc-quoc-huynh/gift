import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/domain/blocs/hydrated_value/cubit.dart';
import 'package:gift_box_satisfactory/static/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/static/resources/sizes.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/welcome.dart';
import 'package:gift_box_satisfactory/ui/router/route.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:gift_box_satisfactory/ui/widgets/coupon_display.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ShopCatalogPage extends StatelessWidget {
  const ShopCatalogPage({
    required this.navigationShell,
    required this.children,
    super.key,
  });

  final StatefulNavigationShell navigationShell;
  final List<Widget> children;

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
              onPressed: () => context.pushRoute(AppRoute.settings),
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
                child: BlocBuilder<HydratedIntCubit, int>(
                  builder: (context, amount) =>
                      CouponDisplay.animated(amount: amount),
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
