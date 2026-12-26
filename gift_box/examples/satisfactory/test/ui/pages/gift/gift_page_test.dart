import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/ui.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/blocs/gift_box/gift_box_bloc.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/sink/sink_page.dart';
import 'package:gift_box_satisfactory/ui/router/app_route.dart';
import 'package:gift_box_satisfactory/ui/router/go_router_config.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';
import '../../../utils.dart';

void main() {
  final bloc = MockGiftBoxBloc();
  final nfcStatus = MockNfcStatusCubit();

  setUpAll(() {
    keepAssetsLoading();
    Injector.instance
      ..registerFactory<GiftBoxBloc>(() => bloc)
      ..registerFactory<NfcStatusCubit>(() => nfcStatus);
  });

  tearDownAll(Injector.instance.reset);

  setUp(() {
    when(bloc.close).thenAnswer((_) => Future<void>.value());
    whenListen(
      nfcStatus,
      const Stream<NfcStatusState>.empty(),
      initialState: const NfcStatusLoadOnSuccess(isEnabled: false),
    );
    when(nfcStatus.check).thenAnswer((_) => Future<void>.value());
    when(nfcStatus.close).thenAnswer((_) => Future<void>.value());
  });

  tearDown(() {
    reset(bloc);
    reset(nfcStatus);
    LocaleSettings.setLocaleSync(AppLocale.en);
  });

  Future<void> pumpPage(
    WidgetTester tester, [
    List<GiftBoxState> states = const [],
    Object? extra = 'a.webp',
  ]) async {
    whenListen(
      bloc,
      Stream.fromIterable(states),
      initialState: const GiftBoxIdle(),
    );
    final router = GoRouter(
      initialLocation: '/gift',
      initialExtra: extra,
      routes: [
        GoRoute(
          name: AppRoute.gift(),
          path: '/gift',
          pageBuilder: GoRouterConfig.buildGiftPage,
        ),
        GoRoute(
          name: AppRoute.sink(),
          path: '/sink',
          builder: (_, _) => const SinkPage(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      TranslationProvider(child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pump();
  }

  PhotoGift findGift(WidgetTester tester) =>
      tester.widget<PhotoGift>(find.byType(PhotoGift));

  testWidgets('shows the closed gift with the photo.', (tester) async {
    await pumpPage(tester);

    final gift = findGift(tester);
    expect(gift.photo, 'a.webp');
    expect(gift.isOpen, isFalse);
    expect(gift.wrongKeys, 0);
    expect(gift.isStopped, isFalse);
  });

  for (final extra in const [null, 7]) {
    testWidgets('shows a plain gift for route extra $extra.', (tester) async {
      await pumpPage(tester, const [], extra);
      expect(findGift(tester).photo, isNull);
    });
  }

  testWidgets('checks on arrival whether NFC is on.', (tester) async {
    await pumpPage(tester);

    verify(nfcStatus.check).called(1);
  });

  testWidgets('opens the gift for the right key.', (tester) async {
    await pumpPage(tester, const [GiftBoxOpenOnSuccess()]);

    final gift = findGift(tester);
    expect(gift.isOpen, isTrue);
    expect(gift.wrongKeys, 0);
  });

  testWidgets('counts every wrong key.', (tester) async {
    await pumpPage(tester, const [
      GiftBoxOpenOnFailure(1),
      GiftBoxOpenOnFailure(2),
    ]);

    final gift = findGift(tester);
    expect(gift.isOpen, isFalse);
    expect(gift.wrongKeys, 2);
  });

  testWidgets('goes to the sink once the gift has opened.', (tester) async {
    await pumpPage(tester);

    findGift(tester).onOpened!();
    await tester.pumpAndSettle();

    expect(find.byType(SinkPage), findsOneWidget);
  });

  testWidgets('has dark status bar icons again on the sink page.', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(top: 72);
    addTearDown(tester.view.reset);
    await pumpPage(tester);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);

    findGift(tester).onOpened!();
    await tester.pumpAndSettle();
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.dark);
  });

  testWidgets('tells when the emulation has stopped.', (tester) async {
    await pumpPage(tester, const [GiftBoxEmulationOnFailure()]);

    expect(findGift(tester).isStopped, isTrue);
  });

  // The linter allows no umlauts here, so the German texts come from the app.
  final german = AppLocale.de.translations.pages.gift;
  for (final (locale, state, text) in [
    (AppLocale.en, const GiftBoxIdle(), 'Hold your key to the phone'),
    (AppLocale.en, const GiftBoxIdle(), 'Turn on NFC'),
    (AppLocale.en, const GiftBoxOpenOnFailure(1), 'Wrong key, try again'),
    (AppLocale.en, const GiftBoxOpenOnSuccess(), 'Your gift is open!'),
    (
      AppLocale.en,
      const GiftBoxEmulationOnFailure(),
      'Too many wrong keys. Restart the app to try again.',
    ),
    (AppLocale.de, const GiftBoxIdle(), german.holdKey),
    (AppLocale.de, const GiftBoxIdle(), german.turnOnNfc),
    (
      AppLocale.de,
      const GiftBoxEmulationOnFailure(),
      german.emulationStopped,
    ),
  ]) {
    testWidgets('reads out "$text".', (tester) async {
      LocaleSettings.setLocaleSync(locale);
      await pumpPage(tester, [state]);
      // Without the animation, a key shows its result at once.
      tester.widget<RivePlayer>(find.byType(RivePlayer)).onFailed!();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();

      expect(find.bySemanticsLabel(text), findsOneWidget);
    });
  }
}
