import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/blocs/app_version/app_version_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/language_option.dart';
import 'package:gift_box_satisfactory/ui/blocs/music_tape/music_tape_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/purchased_items/purchased_items_cubit.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/settings/settings_item.dart';
import 'package:gift_box_satisfactory/ui/pages/settings/settings_page.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  late MockPurchasedItemsCubit purchasedItems;
  late MockAppVersionCubit appVersion;
  late MockMusicTapeBloc musicTape;
  final storage = MockStorage();

  setUpAll(() {
    when(
      // ignore: avoid-dynamic, since it is the method signature.
      () => storage.write(any(), any<dynamic>()),
    ).thenAnswer((_) => Future.value());
    HydratedBloc.storage = storage;
    Injector.instance
      ..registerFactory<PurchasedItemsCubit>(() => purchasedItems)
      ..registerFactory<AppVersionCubit>(() => appVersion);
  });

  setUp(() {
    purchasedItems = MockPurchasedItemsCubit();
    appVersion = MockAppVersionCubit();
    musicTape = MockMusicTapeBloc();
    when(purchasedItems.watch).thenAnswer((_) => Future.value());
    whenListen(
      appVersion,
      const Stream<String>.empty(),
      initialState: '1.0.0',
    );
    whenListen(musicTape, const Stream<bool>.empty(), initialState: false);
  });

  tearDownAll(() async {
    HydratedBloc.storage = null;
    await Injector.instance.reset();
  });

  Future<void> pumpPage(WidgetTester tester, Set<ShopItemId> ids) async {
    whenListen(
      purchasedItems,
      const Stream<PurchasedItemsState>.empty(),
      initialState: PurchasedItemsLoadOnSuccess(ids),
    );
    await tester.pumpWidget(
      TranslationProvider(
        child: MultiBlocProvider(
          providers: [
            BlocProvider<HydratedThemeModeCubit>(
              create: (_) => HydratedThemeModeCubit(
                initialState: ThemeMode.light,
                storageKey: 'theme_mode',
                values: ThemeMode.values,
              ),
            ),
            BlocProvider<HydratedLanguageOptionCubit>(
              create: (_) => HydratedLanguageOptionCubit(
                initialState: LanguageOption.english,
                storageKey: 'locale',
                values: LanguageOption.values,
              ),
            ),
            BlocProvider<MusicTapeBloc>.value(value: musicTape),
          ],
          child: const MaterialApp(home: SettingsPage()),
        ),
      ),
    );
  }

  List<bool> findUnlocked(WidgetTester tester) => [
    for (final title in [
      t.pages.settings.design.label,
      t.pages.settings.language.label,
      t.pages.settings.music.label,
    ])
      tester
          .widget<SettingsItem>(find.widgetWithText(SettingsItem, title))
          .enabled,
  ];

  for (final (name, id, expected) in [
    ('design', ShopItemId.darkMode, [true, false, false]),
    ('language', ShopItemId.germanDrive, [false, true, false]),
    ('music', ShopItemId.musicTape, [false, false, true]),
  ]) {
    testWidgets('unlocks only the $name setting.', (tester) async {
      await pumpPage(tester, {id});

      expect(findUnlocked(tester), expected);
    });
  }
}
