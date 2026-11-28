import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/static/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/blocs/purchased_items_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/settings_cubit.dart';
import 'package:gift_box_satisfactory/ui/pages/settings/page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final purchasedItems = MockPurchasedItemsCubit();
  final settings = MockSettingsCubit();

  setUpAll(() {
    Injector.instance
        .registerFactory<PurchasedItemsCubit>(() => purchasedItems);
  });

  setUp(() {
    when(purchasedItems.watch).thenAnswer((_) => Future.value());
    whenListen(
      settings,
      const Stream<SettingsState>.empty(),
      initialState: const SettingsState(version: '1.0.0'),
    );
  });

  tearDown(() {
    reset(purchasedItems);
    reset(settings);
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
        child: MaterialApp(
          home: BlocProvider<SettingsCubit>.value(
            value: settings,
            child: const SettingsPage(),
          ),
        ),
      ),
    );

    expect(find.text(t.general.error), findsOneWidget);
  });
}
