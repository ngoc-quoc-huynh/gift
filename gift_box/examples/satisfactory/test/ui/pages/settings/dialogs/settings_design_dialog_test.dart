import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/settings/dialogs/settings_design_dialog.dart';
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

  Future<HydratedThemeModeCubit> showDialog(WidgetTester tester) async {
    final cubit = HydratedThemeModeCubit(
      initialState: ThemeMode.light,
      storageKey: 'theme_mode',
      values: ThemeMode.values,
    );
    addTearDown(cubit.close);
    await tester.pumpWidget(
      TranslationProvider(
        child: BlocProvider<HydratedThemeModeCubit>.value(
          value: cubit,
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, _) => Scaffold(
                    body: Builder(
                      builder: (context) => TextButton(
                        onPressed: () => SettingsDesignDialog.show(context),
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

  testWidgets('show saves the picked theme mode on confirm.', (tester) async {
    final cubit = await showDialog(tester);

    await tester.tap(find.text(t.pages.settings.design.dark));
    await tester.pump();
    await tester.tap(find.text(t.general.confirm));
    await tester.pumpAndSettle();

    expect(cubit.state, ThemeMode.dark);
  });

  testWidgets('show keeps the theme mode on cancel.', (tester) async {
    final cubit = await showDialog(tester);

    await tester.tap(find.text(t.pages.settings.design.dark));
    await tester.pump();
    await tester.tap(find.text(t.general.cancel));
    await tester.pumpAndSettle();

    expect(cubit.state, ThemeMode.light);
  });
}
