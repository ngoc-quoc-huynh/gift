import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item_metas/shop_item_metas_cubit.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/destinations/shop_customizer_destination.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../mocks.dart';

void main() {
  testWidgets('shows an error when the shop items fail to load.', (
    tester,
  ) async {
    final cubit = MockShopItemMetasCubit();
    whenListen(
      cubit,
      const Stream<ShopItemMetasState>.empty(),
      initialState: const ShopItemMetasLoadOnFailure(),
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

    expect(find.text(t.general.error), findsOneWidget);
  });
}
