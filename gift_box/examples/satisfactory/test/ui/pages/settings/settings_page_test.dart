import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/blocs/app_version/app_version_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/purchased_items/purchased_items_cubit.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/settings/settings_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final purchasedItems = MockPurchasedItemsCubit();
  final appVersion = MockAppVersionCubit();

  setUpAll(() {
    Injector.instance
      ..registerFactory<PurchasedItemsCubit>(() => purchasedItems)
      ..registerFactory<AppVersionCubit>(() => appVersion);
  });

  setUp(() {
    when(purchasedItems.watch).thenAnswer((_) => Future.value());
    whenListen(
      appVersion,
      const Stream<String>.empty(),
      initialState: '1.0.0',
    );
  });

  tearDown(() {
    reset(purchasedItems);
    reset(appVersion);
  });

  tearDownAll(Injector.instance.reset);

  testWidgets('shows an error when the purchases fail to load.', (
    tester,
  ) async {
    whenListen(
      purchasedItems,
      const Stream<PurchasedItemsState>.empty(),
      initialState: const PurchasedItemsLoadOnFailure(),
    );

    await tester.pumpWidget(
      TranslationProvider(
        child: const MaterialApp(home: SettingsPage()),
      ),
    );

    expect(find.text(t.general.error), findsOneWidget);
  });
}
