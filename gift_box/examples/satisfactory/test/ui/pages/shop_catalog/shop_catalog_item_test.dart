import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/shop_catalog_item.dart';
import 'package:gift_box_satisfactory/ui/router/app_route.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('opens the item when tapped.', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(
            body: ShopCatalogItem(
              item: ShopItem.germanDrive,
              isPurchased: false,
            ),
          ),
        ),
        GoRoute(
          name: AppRoute.shopItem(),
          path: '/item/:id',
          builder: (_, state) => Text(state.pathParameters['id']!),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      TranslationProvider(child: MaterialApp.router(routerConfig: router)),
    );
    await tester.tap(find.byType(ShopCatalogItem));
    await tester.pumpAndSettle();

    expect(find.text(ShopItem.germanDrive.id), findsOneWidget);
    expect(router.canPop(), isTrue);
  });
}
