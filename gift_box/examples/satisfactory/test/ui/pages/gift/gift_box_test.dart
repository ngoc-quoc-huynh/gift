import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/ui.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/blocs/gift_box/gift_box_bloc.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/gift/gift_box.dart';
import 'package:gift_box_satisfactory/ui/router/app_route.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';
import '../../../utils.dart';

void main() {
  final bloc = MockGiftBoxBloc();

  setUpAll(() {
    keepAssetsLoading();
    Injector.instance.registerFactory<GiftBoxBloc>(() => bloc);
  });

  tearDownAll(Injector.instance.reset);

  setUp(() => when(bloc.close).thenAnswer((_) => Future<void>.value()));

  tearDown(() => reset(bloc));

  Future<void> pumpGiftBox(
    WidgetTester tester, [
    List<GiftBoxState> states = const [],
  ]) async {
    whenListen(
      bloc,
      Stream.fromIterable(states),
      initialState: const GiftBoxIdle(),
    );
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp.router(
          routerConfig: GoRouter(
            initialLocation: '/gift',
            routes: [
              GoRoute(
                name: AppRoute.gift(),
                path: '/gift',
                builder: (_, _) => const Scaffold(body: GiftBox()),
              ),
              GoRoute(
                name: AppRoute.sink(),
                path: '/sink',
                builder: (_, _) => const Text('sink'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
  }

  GiftAnimation findGift(WidgetTester tester) =>
      tester.widget<GiftAnimation>(find.byType(GiftAnimation));

  testWidgets('opens the gift for the right key.', (tester) async {
    await pumpGiftBox(tester, const [GiftBoxOpenOnSuccess()]);

    final gift = findGift(tester);
    expect(gift.isOpen, isTrue);
    expect(gift.wrongKeys, 0);
  });

  testWidgets('counts every wrong key.', (tester) async {
    await pumpGiftBox(tester, const [
      GiftBoxOpenOnFailure(1),
      GiftBoxOpenOnFailure(2),
    ]);

    final gift = findGift(tester);
    expect(gift.isOpen, isFalse);
    expect(gift.wrongKeys, 2);
  });

  testWidgets('goes to the sink once the gift has opened.', (tester) async {
    await pumpGiftBox(tester);

    findGift(tester).onOpened!();
    await tester.pumpAndSettle();

    expect(find.text('sink'), findsOneWidget);
  });

  testWidgets('tells when the emulation has stopped.', (tester) async {
    await pumpGiftBox(tester, const [GiftBoxEmulationOnFailure()]);

    expect(
      find.text('Too many wrong keys. Restart the app to try again.'),
      findsOneWidget,
    );
  });
}
