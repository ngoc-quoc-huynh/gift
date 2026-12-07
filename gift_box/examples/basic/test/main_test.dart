import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_basic/injector.dart';
import 'package:gift_box_basic/main.dart';
import 'package:gift_box_basic/ui/blocs/gift_box/gift_box_cubit.dart';
import 'package:gift_box_basic/ui/pages/gift/gift_page.dart';
import 'package:mocktail/mocktail.dart';

import 'mocks.dart';

void main() {
  final cubit = MockGiftBoxCubit();

  setUpAll(
    () => Injector.instance.registerFactory<GiftBoxCubit>(() => cubit),
  );

  tearDownAll(Injector.instance.reset);

  testWidgets('shows the gift page.', (tester) async {
    whenListen(
      cubit,
      const Stream<GiftBoxState>.empty(),
      initialState: const GiftBoxWaiting(),
    );
    when(
      () => cubit.start(
        aid: any(named: 'aid'),
        pin: any(named: 'pin'),
      ),
    ).thenAnswer((_) => Future<void>.value());
    when(cubit.close).thenAnswer((_) => Future<void>.value());

    await tester.pumpWidget(const App());

    expect(find.byType(GiftPage), findsOneWidget);
  });
}
