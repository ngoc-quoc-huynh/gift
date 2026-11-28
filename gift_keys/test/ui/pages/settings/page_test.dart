import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_keys/ui/blocs/key_metas/key_metas_cubit.dart';
import 'package:gift_keys/ui/blocs/language_option.dart';
import 'package:gift_keys/ui/blocs/settings/settings_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/license/page.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/cache.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/design.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/feedback.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/language.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/reset.dart';
import 'package:gift_keys/ui/pages/settings/page.dart';
import 'package:gift_keys/ui/resources/theme.dart';
import 'package:gift_keys/ui/router/routes.dart';
import 'package:gift_keys/ui/utils/theme_data_extension.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final themeModeCubit = MockThemeModeHydratedValueCubit();
  when(themeModeCubit.close).thenAnswer((_) => Future.value());
  final languageOptionCubit = MockLanguageOptionHydratedValueCubit();
  when(languageOptionCubit.close).thenAnswer((_) => Future.value());
  final keyMetasBloc = MockKeyMetasCubit();
  final settingsCubit = MockSettingsCubit();
  whenListen(
    settingsCubit,
    const Stream<SettingsState>.empty(),
    initialState: const SettingsInitial(version: '1.0.0'),
  );
  final widget = MultiBlocProvider(
    providers: [
      BlocProvider<ThemeModeHydratedValueCubit>(create: (_) => themeModeCubit),
      BlocProvider<LanguageOptionHydratedValueCubit>(
        create: (_) => languageOptionCubit,
      ),
      BlocProvider<KeyMetasCubit>(create: (_) => keyMetasBloc),
      BlocProvider<SettingsCubit>.value(value: settingsCubit),
    ],
    child: const SettingsPage(),
  );

  group('items', () {
    final theme = CustomTheme.lightTheme(const TextTheme());
    final app = MaterialApp.router(
      theme: theme,
      routerConfig: GoRouter(
        routes: [GoRoute(path: '/', builder: (context, state) => widget)],
      ),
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
      keyMetasBloc,
      const Stream<KeyMetasState>.empty(),
      initialState: const KeyMetasLoadOnSuccess([]),
    );

    testWidgets('shows SettingsDesignDialog correctly.', (tester) async {
      await tester.pumpWidget(
        TranslationProvider(child: app),
      );
      await tester.tap(find.byIcon(Icons.brightness_6_rounded));
      await tester.pump();

      expect(find.byType(SettingsDesignDialog), findsOneWidget);
    });

    testWidgets('shows SettingsLanguageDialog correctly.', (tester) async {
      await tester.pumpWidget(
        TranslationProvider(child: app),
      );
      await tester.tap(find.byIcon(Icons.flag_outlined));
      await tester.pump();

      expect(find.byType(SettingsLanguageDialog), findsOneWidget);
    });

    testWidgets('shows SettingsCacheDialog correctly.', (tester) async {
      await tester.pumpWidget(
        TranslationProvider(child: app),
      );
      await tester.tap(find.byIcon(Icons.cached_outlined));
      await tester.pump();

      expect(find.byType(SettingsCacheDialog), findsOneWidget);
    });

    testWidgets('shows SettingsResetDialog correctly.', (tester) async {
      await tester.pumpWidget(
        TranslationProvider(child: app),
      );
      await tester.tap(find.byIcon(Icons.restart_alt));
      await tester.pump();

      expect(find.byType(SettingsResetDialog), findsOneWidget);
    });

    testWidgets('shows SettingsFeedbackDialog correctly.', (tester) async {
      await tester.pumpWidget(
        TranslationProvider(child: app),
      );
      await tester.tap(find.byIcon(Icons.feedback_outlined));
      await tester.pump();

      expect(find.byType(SettingsFeedbackDialog), findsOneWidget);
    });

    testWidgets('shows CustomLicensePage correctly.', (tester) async {
      final app = MaterialApp.router(
        theme: theme,
        routerConfig: GoRouter(
          routes: [
            GoRoute(path: '/', builder: (context, state) => widget),
            GoRoute(
              name: Routes.licensePage(),
              path: '/license',
              builder: (context, state) => BlocProvider<SettingsCubit>.value(
                value: settingsCubit,
                child: const CustomLicensePage(),
              ),
            ),
          ],
        ),
      );
      await tester.pumpWidget(
        TranslationProvider(child: app),
      );
      await tester.tap(find.byIcon(Icons.library_books_outlined));
      await tester.pumpAndSettle();

      expect(find.byType(CustomLicensePage), findsOneWidget);
    });
  });

  group('SnackBars', () {
    final theme = CustomTheme.lightTheme(const TextTheme());
    final app = MaterialApp(theme: theme, home: widget);

    testWidgets('shows success snack bar when language changes.', (
      tester,
    ) async {
      whenListen(
        themeModeCubit,
        const Stream<ThemeMode>.empty(),
        initialState: ThemeMode.light,
      );
      whenListen(
        languageOptionCubit,
        Stream.value(LanguageOption.german),
        initialState: LanguageOption.english,
      );
      whenListen(
        keyMetasBloc,
        const Stream<KeyMetasState>.empty(),
        initialState: const KeyMetasLoadOnSuccess([]),
      );

      await tester.pumpWidget(
        TranslationProvider(child: app),
      );
      await tester.pump();
      await tester.pump();

      final snackBar = find.byType(SnackBar);
      expect(snackBar, findsOneWidget);
      final snackBarWidget = tester.widget<SnackBar>(snackBar);
      expect(snackBarWidget.backgroundColor, theme.customColors.success);
    });

    testWidgets('shows language snack bar in the new language.', (
      tester,
    ) async {
      addTearDown(() => LocaleSettings.setLocaleSync(.en));
      whenListen(
        themeModeCubit,
        const Stream<ThemeMode>.empty(),
        initialState: ThemeMode.light,
      );
      whenListen(
        languageOptionCubit,
        Stream.value(LanguageOption.german),
        initialState: LanguageOption.english,
      );
      whenListen(
        keyMetasBloc,
        const Stream<KeyMetasState>.empty(),
        initialState: const KeyMetasLoadOnSuccess([]),
      );

      // Switches the locale first, like the app does.
      final localeListener =
          BlocListener<LanguageOptionHydratedValueCubit, LanguageOption>(
            bloc: languageOptionCubit,
            listener: (_, _) => LocaleSettings.setLocaleSync(.de),
            child: app,
          );
      await tester.pumpWidget(TranslationProvider(child: localeListener));
      await tester.pump();
      await tester.pump();

      expect(
        find.text(AppLocale.de.translations.pages.settings.languageUpdate),
        findsOneWidget,
      );
    });

    testWidgets('shows success snack bar when theme mode changes.', (
      tester,
    ) async {
      whenListen(
        themeModeCubit,
        Stream.value(ThemeMode.dark),
        initialState: ThemeMode.light,
      );
      whenListen(
        languageOptionCubit,
        const Stream<LanguageOption>.empty(),
        initialState: LanguageOption.english,
      );
      whenListen(
        keyMetasBloc,
        const Stream<KeyMetasState>.empty(),
        initialState: const KeyMetasLoadOnSuccess([]),
      );

      await tester.pumpWidget(
        TranslationProvider(child: app),
      );
      await tester.pump();

      final snackBar = find.byType(SnackBar);
      expect(snackBar, findsOneWidget);
      final snackBarWidget = tester.widget<SnackBar>(snackBar);
      expect(snackBarWidget.backgroundColor, theme.customColors.success);
    });

    testWidgets('shows success snack bar when keys are reset.', (
      tester,
    ) async {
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
        keyMetasBloc,
        Stream.value(const KeyMetasResetOnSuccess([])),
        initialState: const KeyMetasLoadOnSuccess([]),
      );

      await tester.pumpWidget(
        TranslationProvider(child: app),
      );
      await tester.pump();

      final snackBar = find.byType(SnackBar);
      expect(snackBar, findsOneWidget);
      final snackBarWidget = tester.widget<SnackBar>(snackBar);
      expect(snackBarWidget.backgroundColor, theme.customColors.success);
    });

    testWidgets('shows error snack bar when keys state changes.', (
      tester,
    ) async {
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
        keyMetasBloc,
        Stream.value(const KeyMetasResetOnFailure([])),
        initialState: const KeyMetasLoadOnSuccess([]),
      );

      await tester.pumpWidget(
        TranslationProvider(child: app),
      );
      await tester.pump();

      final snackBar = find.byType(SnackBar);
      expect(snackBar, findsOneWidget);
      final snackBarWidget = tester.widget<SnackBar>(snackBar);
      expect(snackBarWidget.backgroundColor, theme.colorScheme.error);
    });

    for (final (description, state, color) in [
      (
        'success snack bar when cache is cleared',
        const SettingsCacheOnSuccess(version: '1.0.0'),
        theme.customColors.success,
      ),
      (
        'error snack bar when cache cannot be cleared',
        const SettingsCacheOnFailure(version: '1.0.0'),
        theme.colorScheme.error,
      ),
      (
        'error snack bar when feedback cannot be opened',
        const SettingsFeedbackOnFailure(version: '1.0.0'),
        theme.colorScheme.error,
      ),
    ]) {
      testWidgets('shows $description.', (tester) async {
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
          keyMetasBloc,
          const Stream<KeyMetasState>.empty(),
          initialState: const KeyMetasLoadOnSuccess([]),
        );
        whenListen(
          settingsCubit,
          Stream.value(state),
          initialState: const SettingsInitial(version: '1.0.0'),
        );
        addTearDown(
          () => whenListen(
            settingsCubit,
            const Stream<SettingsState>.empty(),
            initialState: const SettingsInitial(version: '1.0.0'),
          ),
        );

        await tester.pumpWidget(
          TranslationProvider(child: app),
        );
        await tester.pump();

        final snackBar = find.byType(SnackBar);
        expect(snackBar, findsOneWidget);
        final snackBarWidget = tester.widget<SnackBar>(snackBar);
        expect(snackBarWidget.backgroundColor, color);
      });
    }
  });
}
