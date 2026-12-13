import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item_metas/shop_item_metas_cubit.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/destinations/shop_customizer_destination.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/shop_catalog_item.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../mocks.dart';

void main() {
  testWidgets('shows only the items of the destination.', (tester) async {
    final cubit = MockShopItemMetasCubit();
    whenListen(
      cubit,
      const Stream<ShopItemMetasState>.empty(),
      initialState: ShopItemMetasLoadOnSuccess([
        for (final id in ShopItemId.values)
          ShopItemMeta(id: id, price: 1, isPurchased: false),
      ]),
    );

    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: BlocProvider<ShopItemMetasCubit>.value(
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
          .map((item) => item.meta.id),
      [ShopItemId.darkMode, ShopItemId.germanDrive],
    );
  });
}
