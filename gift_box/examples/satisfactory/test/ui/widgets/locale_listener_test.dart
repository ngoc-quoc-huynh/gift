import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/language_option.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/widgets/locale_listener.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final storage = MockStorage();

  setUpAll(() {
    when(
      // ignore: avoid-dynamic, since it is the method signature.
      () => storage.write(any(), any<dynamic>()),
    ).thenAnswer((_) => Future.value());
    HydratedBloc.storage = storage;
  });

  tearDownAll(() => HydratedBloc.storage = null);

  tearDown(() => LocaleSettings.setLocaleSync(AppLocale.en));

  Future<HydratedLanguageOptionCubit> pumpListener(
    WidgetTester tester,
    LanguageOption initialState,
  ) async {
    final cubit = HydratedLanguageOptionCubit(
      initialState: initialState,
      storageKey: 'locale',
      values: LanguageOption.values,
    );
    addTearDown(cubit.close);
    await tester.pumpWidget(
      TranslationProvider(
        child: BlocProvider<HydratedLanguageOptionCubit>.value(
          value: cubit,
          child: const LocaleListener(child: SizedBox()),
        ),
      ),
    );

    return cubit;
  }

  testWidgets('applies the saved language at the start.', (tester) async {
    await pumpListener(tester, LanguageOption.german);

    expect(LocaleSettings.currentLocale, AppLocale.de);
  });

  testWidgets('applies a changed language.', (tester) async {
    final cubit = await pumpListener(tester, LanguageOption.german);

    cubit.update(LanguageOption.english);
    await tester.pump();

    expect(LocaleSettings.currentLocale, AppLocale.en);
  });

  testWidgets('follows the device language for system.', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await pumpListener(tester, LanguageOption.system);

    expect(LocaleSettings.currentLocale, AppLocale.de);
  });
}
