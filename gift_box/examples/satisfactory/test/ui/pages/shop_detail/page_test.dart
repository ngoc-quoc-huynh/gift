import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/blocs/hydrated_value/cubit.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/static/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/static/resources/asset.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_detail/page.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final shopApi = MockShopRepository();
  final storage = MockStorage();
  const item = ShopItem(
    id: 'coffee-cup',
    price: 5,
    asset: Asset.coffeeCup,
    height: 100,
  );

  setUpAll(() {
    when(
      // ignore: avoid-dynamic, since it is the method signature.
      () => storage.write(any(), any<dynamic>()),
    ).thenAnswer((_) => Future.value());
    HydratedBloc.storage = storage;
    Injector.instance.registerSingleton<ShopRepository>(shopApi);
  });

  tearDownAll(() async {
    HydratedBloc.storage = null;
    await Injector.instance.reset();
  });

  testWidgets('disables checkout without enough coupons.', (tester) async {
    when(() => shopApi.loadItem(item.id)).thenAnswer((_) async => item);

    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: BlocProvider<HydratedIntCubit>(
            create: (_) =>
                HydratedIntCubit(initialState: 3, storageKey: 'coupon_amount'),
            child: ShopDetailPage(id: item.id),
          ),
        ),
      ),
    );
    await tester.pump();

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });
}
