import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/locale.dart';
import 'package:gift_box_satisfactory/static/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/blocs/hydrated_value_cubit.dart';
import 'package:gift_box_satisfactory/ui/pages/settings/dialogs/language.dart';
import 'package:go_router/go_router.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks.dart';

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

  Future<HydratedTranslationLocalePreferenceCubit> showDialog(
    WidgetTester tester,
  ) async {
    final cubit = HydratedTranslationLocalePreferenceCubit(
      initialState: TranslationLocalePreference.english,
      storageKey: 'locale',
      values: TranslationLocalePreference.values,
    );
    addTearDown(cubit.close);
    await tester.pumpWidget(
      TranslationProvider(
        child: BlocProvider<HydratedTranslationLocalePreferenceCubit>.value(
          value: cubit,
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, _) => Scaffold(
                    body: Builder(
                      builder: (context) => TextButton(
                        onPressed: () => SettingsLanguageDialog.show(context),
                        child: const Text('Open'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    return cubit;
  }

  testWidgets('show saves the picked language on confirm.', (tester) async {
    final cubit = await showDialog(tester);

    await tester.tap(find.text(t.pages.settings.language.german));
    await tester.pump();
    await tester.tap(find.text(t.general.confirm));
    await tester.pumpAndSettle();

    expect(cubit.state, TranslationLocalePreference.german);
  });

  testWidgets('show keeps the language on cancel.', (tester) async {
    final cubit = await showDialog(tester);

    await tester.tap(find.text(t.pages.settings.language.german));
    await tester.pump();
    await tester.tap(find.text(t.general.cancel));
    await tester.pumpAndSettle();

    expect(cubit.state, TranslationLocalePreference.english);
  });
}
