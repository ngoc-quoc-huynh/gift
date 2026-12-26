import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/ui.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/timer/timer_page.dart';
import 'package:gift_box_satisfactory/ui/resources/config.dart';
import 'package:gift_box_satisfactory/ui/router/app_route.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';
import '../../../utils.dart';

void main() {
  final countdown = MockCountdownCubit();
  final images = MockImagesCubit();

  setUpAll(() {
    keepAssetsLoading();
    Injector.instance
      ..registerFactory<CountdownCubit>(() => countdown)
      ..registerFactory<ImagesCubit>(() => images);
  });
  tearDownAll(Injector.instance.reset);

  tearDown(() {
    reset(countdown);
    reset(images);
    LocaleSettings.setLocaleSync(AppLocale.en);
  });

  Future<void> pumpPage(WidgetTester tester, CountdownState state) {
    whenListen(
      images,
      const Stream<ImagesState>.empty(),
      initialState: const ImagesLoadOnSuccess(['a.webp']),
    );
    whenListen(
      countdown,
      const Stream<CountdownState>.empty(),
      initialState: state,
    );
    when(() => countdown.watch(Config.birthday))
        .thenAnswer((_) => Future<void>.value());
    when(images.load).thenAnswer((_) => Future<void>.value());
    when(images.close).thenAnswer((_) => Future<void>.value());
    when(countdown.close).thenAnswer((_) => Future<void>.value());
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const TimerPage(),
          routes: [
            GoRoute(
              path: 'gift',
              name: AppRoute.gift(),
              builder: (_, state) => Text('Gift page: ${state.extra}'),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    return tester.pumpWidget(
      TranslationProvider(child: MaterialApp.router(routerConfig: router)),
    );
  }

  for (final (locale, label, finalMinute, button) in const [
    (
      AppLocale.en,
      '2 days, 1 hour, 1 minute',
      'Less than a minute',
      'See your gift',
    ),
    (
      AppLocale.de,
      '2 Tage, 1 Stunde, 1 Minute',
      'Weniger als eine Minute',
      'Zum Geschenk',
    ),
  ]) {
    testWidgets('counts down to the birthday in $locale.', (tester) async {
      LocaleSettings.setLocaleSync(locale);
      await pumpPage(
        tester,
        const CountdownRunning(Duration(days: 2, hours: 1, minutes: 1)),
      );
      verify(() => countdown.watch(Config.birthday)).called(1);
      verify(images.load).called(1);
      expect(find.bySemanticsLabel(label), findsOneWidget);
      expect(find.byType(CarouselView), findsOneWidget);
    });

    testWidgets('announces the final minute in $locale.', (tester) async {
      LocaleSettings.setLocaleSync(locale);
      await pumpPage(tester, const CountdownRunning(Duration(seconds: 59)));
      expect(find.bySemanticsLabel(finalMinute), findsOneWidget);
    });

    testWidgets('goes to the gift with the photo in front in $locale.', (
      tester,
    ) async {
      LocaleSettings.setLocaleSync(locale);
      await pumpPage(tester, const CountdownFinished());
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      expect(find.text('Gift page: a.webp'), findsOneWidget);
    });
  }
}
