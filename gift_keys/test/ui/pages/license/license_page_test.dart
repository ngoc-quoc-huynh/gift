import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/app_version/app_version_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/license/license_page.dart';
import 'package:gift_keys/ui/resources/assets.dart';
import 'package:gift_keys/ui/resources/theme.dart';
import 'package:gift_keys/ui/router/route.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Route;
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final appVersionCubit = MockAppVersionCubit();
  const version = '1.0.0';

  setUpAll(
    () => Injector.instance.registerFactory<AppVersionCubit>(
      () => appVersionCubit,
    ),
  );

  tearDownAll(Injector.instance.reset);

  setUp(() {
    whenListen(
      appVersionCubit,
      const Stream<String>.empty(),
      initialState: version,
    );
    when(appVersionCubit.close).thenAnswer((_) => Future.value());
  });

  tearDown(() => reset(appVersionCubit));

  // Pushes the page on top of a home page, like the settings page does.
  Widget app() => TranslationProvider(
    child: Builder(
      builder: (context) => MaterialApp.router(
        theme: CustomTheme.lightTheme,
        locale: TranslationProvider.of(context).flutterLocale,
        supportedLocales: AppLocaleUtils.supportedLocales,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, _) => Scaffold(
                body: TextButton(
                  onPressed: () => context.pushRoute(.licensePage),
                  child: const Text('home'),
                ),
              ),
            ),
            GoRoute(
              name: Route.licensePage.name,
              path: '/license',
              builder: (_, _) => const CustomLicensePage(),
            ),
          ],
        ),
      ),
    ),
  );

  Future<void> openLicensePage(WidgetTester tester) async {
    await tester.pumpWidget(app());
    await tester.tap(find.text('home'));
    await tester.pumpAndSettle();
  }

  final icon = find.image(const AssetImage(Assets.launcherIcon));

  testWidgets('shows the app name, version, legalese and icon.', (
    tester,
  ) async {
    await openLicensePage(tester);

    final translations = AppLocale.en.translations;
    expect(find.text(translations.appName), findsOneWidget);
    expect(find.text(version), findsOneWidget);
    expect(find.text(translations.pages.license.copyright), findsOneWidget);
    expect(icon, findsOneWidget);
  });

  testWidgets('does not announce the header as an image.', (tester) async {
    await openLicensePage(tester);

    expect(
      tester.getSemantics(find.text(version)),
      isSemantics(isImage: false),
    );
  });

  testWidgets('fits German at twice the text size on a small screen.', (
    tester,
  ) async {
    LocaleSettings.setLocaleSync(.de);
    addTearDown(() => LocaleSettings.setLocaleSync(.en));
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await openLicensePage(tester);

    expect(tester.takeException(), isNull);
    expect(
      find.text(AppLocale.de.translations.pages.license.copyright),
      findsOneWidget,
    );
  });

  testWidgets('returns to the previous page on system back.', (tester) async {
    await openLicensePage(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(CustomLicensePage), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });
}
