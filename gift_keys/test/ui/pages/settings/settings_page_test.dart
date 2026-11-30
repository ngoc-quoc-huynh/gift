import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/app_version/app_version_cubit.dart';
import 'package:gift_keys/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_keys/ui/blocs/language_option.dart';
import 'package:gift_keys/ui/blocs/settings/settings_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/license/license_page.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/settings_cache_dialog.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/settings_design_dialog.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/settings_feedback_dialog.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/settings_language_dialog.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/settings_reset_dialog.dart';
import 'package:gift_keys/ui/pages/settings/settings_page.dart';
import 'package:gift_keys/ui/resources/theme.dart';
import 'package:gift_keys/ui/router/route.dart';
import 'package:gift_keys/ui/utils/theme_data_extension.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Route;
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';
import '../../../utils.dart';

void main() {
  final themeModeCubit = MockThemeModeHydratedValueCubit();
  final languageOptionCubit = MockLanguageOptionHydratedValueCubit();
  final appVersionCubit = MockAppVersionCubit();
  final settingsCubit = MockSettingsCubit();
  final lightTheme = CustomTheme.lightTheme;

  setUpAll(
    () => Injector.instance
      ..registerFactory<AppVersionCubit>(() => appVersionCubit)
      ..registerFactory<SettingsCubit>(() => settingsCubit),
  );

  tearDownAll(Injector.instance.reset);

  setUp(() {
    whenListen(
      appVersionCubit,
      const Stream<String>.empty(),
      initialState: '1.0.0',
    );
    whenListen(
      themeModeCubit,
      const Stream<ThemeMode>.empty(),
      initialState: ThemeMode.light,
    );
    whenListen(
      languageOptionCubit,
      const Stream<LanguageOption>.empty(),
      initialState: LanguageOption.english,
    );
    whenListen(
      settingsCubit,
      const Stream<SettingsState>.empty(),
      initialState: const SettingsInitial(),
    );
    when(settingsCubit.close).thenAnswer((_) => Future<void>.value());
    when(appVersionCubit.close).thenAnswer((_) => Future<void>.value());
  });

  tearDown(() {
    reset(themeModeCubit);
    reset(languageOptionCubit);
    reset(settingsCubit);
    reset(appVersionCubit);
  });

  // Mirrors main.dart: app-wide preference cubits above a themed router.
  Widget app() {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const SettingsPage()),
        GoRoute(
          name: Route.licensePage.name,
          path: '/license',
          builder: (_, _) => const CustomLicensePage(),
        ),
      ],
    );
    addTearDown(router.dispose);

    return TranslationProvider(
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeModeHydratedValueCubit>.value(
            value: themeModeCubit,
          ),
          BlocProvider<LanguageOptionHydratedValueCubit>.value(
            value: languageOptionCubit,
          ),
        ],
        child: BlocBuilder<ThemeModeHydratedValueCubit, ThemeMode>(
          builder: (_, themeMode) => MaterialApp.router(
            theme: lightTheme,
            darkTheme: CustomTheme.darkTheme,
            themeMode: themeMode,
            routerConfig: router,
          ),
        ),
      ),
    );
  }

  group('items', () {
    for (final (icon, dialog) in [
      (Icons.brightness_6_rounded, SettingsDesignDialog),
      (Icons.flag_outlined, SettingsLanguageDialog),
      (Icons.cached_outlined, SettingsCacheDialog),
      (Icons.restart_alt, SettingsResetDialog),
      (Icons.feedback_outlined, SettingsFeedbackDialog),
    ]) {
      testWidgets('opens $dialog on tap.', (tester) async {
        await tester.pumpWidget(app());
        await tester.tap(find.byIcon(icon));
        await tester.pump();

        expect(find.byType(dialog), findsOneWidget);
      });
    }

    testWidgets('opens the design dialog with the current theme mode.', (
      tester,
    ) async {
      whenListen(
        themeModeCubit,
        const Stream<ThemeMode>.empty(),
        initialState: ThemeMode.dark,
      );
      await tester.pumpWidget(app());
      await tester.tap(find.byIcon(Icons.brightness_6_rounded));
      await tester.pump();

      final dialog = tester.widget<SettingsDesignDialog>(
        find.byType(SettingsDesignDialog),
      );
      expect(dialog.initialValue, ThemeMode.dark);
    });

    testWidgets('opens the language dialog with the current language.', (
      tester,
    ) async {
      whenListen(
        languageOptionCubit,
        const Stream<LanguageOption>.empty(),
        initialState: LanguageOption.german,
      );
      await tester.pumpWidget(app());
      await tester.tap(find.byIcon(Icons.flag_outlined));
      await tester.pump();

      final dialog = tester.widget<SettingsLanguageDialog>(
        find.byType(SettingsLanguageDialog),
      );
      expect(dialog.initialValue, LanguageOption.german);
    });

    testWidgets('shows the app version.', (tester) async {
      await tester.pumpWidget(app());

      expect(find.text('1.0.0'), findsOneWidget);
    });

    testWidgets('opens CustomLicensePage on tap.', (tester) async {
      await tester.pumpWidget(app());
      await tester.tap(find.byIcon(Icons.library_books_outlined));
      await tester.pumpAndSettle();

      expect(find.byType(CustomLicensePage), findsOneWidget);
    });
  });

  group('snack bars', () {
    void expectSnackBar(WidgetTester tester, String message, Color color) {
      expect(find.text(message), findsOneWidget);
      expect(
        tester.widget<SnackBar>(find.byType(SnackBar)).backgroundColor,
        color,
      );
    }

    // ignore: missing-test-assertion, expectSnackBar asserts.
    testWidgets('shows a success snack bar when the language changes.', (
      tester,
    ) async {
      whenListen(
        languageOptionCubit,
        Stream.value(LanguageOption.german),
        initialState: LanguageOption.english,
      );

      await tester.pumpWidget(app());
      await tester.pump();
      await tester.pump();

      expectSnackBar(
        tester,
        t.pages.settings.languageUpdate,
        lightTheme.customColors.success,
      );
    });

    testWidgets('shows the language snack bar in the new language.', (
      tester,
    ) async {
      addTearDown(() => LocaleSettings.setLocaleSync(.en));
      whenListen(
        languageOptionCubit,
        Stream.value(LanguageOption.german),
        initialState: LanguageOption.english,
      );

      // Switches the locale first, like the app does.
      await tester.pumpWidget(
        BlocListener<LanguageOptionHydratedValueCubit, LanguageOption>(
          bloc: languageOptionCubit,
          listener: (_, _) => LocaleSettings.setLocaleSync(.de),
          child: app(),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(
        find.text(AppLocale.de.translations.pages.settings.languageUpdate),
        findsOneWidget,
      );
    });

    // ignore: missing-test-assertion, expectSnackBar asserts.
    testWidgets('shows a success snack bar when the theme mode changes.', (
      tester,
    ) async {
      whenListen(
        themeModeCubit,
        Stream.value(ThemeMode.dark),
        initialState: ThemeMode.light,
      );

      await tester.pumpWidget(app());
      await tester.pump();

      expectSnackBar(
        tester,
        t.pages.settings.designUpdate,
        lightTheme.customColors.success,
      );
    });

    for (final (description, state, message, color) in [
      (
        'a success snack bar when the cache is cleared',
        const SettingsCacheOnSuccess(),
        t.pages.settings.cacheUpdate,
        lightTheme.customColors.success,
      ),
      (
        'an error snack bar when the cache cannot be cleared',
        const SettingsCacheOnFailure(),
        t.general.error,
        lightTheme.colorScheme.error,
      ),
      (
        'an error snack bar when feedback cannot be opened',
        const SettingsFeedbackOnFailure(),
        t.general.error,
        lightTheme.colorScheme.error,
      ),
      (
        'a success snack bar when the keys are reset',
        const SettingsResetOnSuccess(),
        t.pages.settings.resetUpdate,
        lightTheme.customColors.success,
      ),
      (
        'an error snack bar when the keys cannot be reset',
        const SettingsResetOnFailure(),
        t.general.error,
        lightTheme.colorScheme.error,
      ),
    ]) {
      // ignore: missing-test-assertion, expectSnackBar asserts.
      testWidgets('shows $description.', (tester) async {
        whenListen(
          settingsCubit,
          Stream.value(state),
          initialState: const SettingsInitial(),
        );

        await tester.pumpWidget(app());
        await tester.pump();

        expectSnackBar(tester, message, color);
      });
    }
  });

  group('image cache', () {
    for (final (description, state, pendingImages) in [
      (
        'clears it when the cache is cleared',
        const SettingsCacheOnSuccess(),
        0,
      ),
      (
        'clears it when keys are reset',
        const SettingsResetOnSuccess(),
        0,
      ),
      (
        'keeps it when the cache cannot be cleared',
        const SettingsCacheOnFailure(),
        1,
      ),
      (
        'keeps it when keys cannot be reset',
        const SettingsResetOnFailure(),
        1,
      ),
    ]) {
      testWidgets('$description.', (tester) async {
        whenListen(
          settingsCubit,
          Stream.value(state),
          initialState: const SettingsInitial(),
        );

        addPendingImage();
        await tester.pumpWidget(app());
        await tester.pump();

        expect(imageCache.pendingImageCount, pendingImages);
      });
    }
  });
}
