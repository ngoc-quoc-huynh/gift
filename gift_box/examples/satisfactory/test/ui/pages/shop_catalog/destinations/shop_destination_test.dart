import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/ui/blocs/purchased_items/purchased_items_cubit.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/destinations/shop_customizer_destination.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/shop_catalog_item.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../mocks.dart';

void main() {
  testWidgets('shows the items of the destination with their purchases.', (
    tester,
  ) async {
    final cubit = MockPurchasedItemsCubit();
    whenListen(
      cubit,
      const Stream<PurchasedItemsState>.empty(),
      initialState: const PurchasedItemsLoadOnSuccess({ShopItem.darkMode}),
    );

    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: BlocProvider<PurchasedItemsCubit>.value(
            value: cubit,
            child: const Scaffold(body: ShopCustomizerDestination()),
          ),
        ),
      ),
    );

    expect(
      tester
          .widgetList<ShopCatalogItem>(
            find.byType(ShopCatalogItem, skipOffstage: false),
          )
          .map((item) => (item.item, item.isPurchased)),
      [(ShopItem.darkMode, true), (ShopItem.germanDrive, false)],
    );
  });
}
