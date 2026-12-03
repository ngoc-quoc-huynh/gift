import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/settings_design_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks.dart';
import '../../../../utils.dart';

void main() {
  final cubit = MockThemeModeHydratedValueCubit();

  setUpAll(() => registerFallbackValue(ThemeMode.system));

  setUp(
    () => whenListen(
      cubit,
      const Stream<ThemeMode>.empty(),
      initialState: ThemeMode.light,
    ),
  );

  tearDown(() => reset(cubit));

  Future<void> showDialog(WidgetTester tester, ThemeMode current) async {
    when(() => cubit.state).thenReturn(current);
    await tester.pumpWidget(
      TranslationProvider(
        child: BlocProvider<ThemeModeHydratedValueCubit>.value(
          value: cubit,
          child: const TestGoRouter(
            onReady: SettingsDesignDialog.show,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  final design = t.pages.settings.dialogs.design;
  for (final (title, picked, current) in [
    (design.bright, ThemeMode.light, ThemeMode.dark),
    (design.dark, ThemeMode.dark, ThemeMode.light),
    (design.device, ThemeMode.system, ThemeMode.light),
  ]) {
    // ignore: missing-test-assertion, verify is sufficient.
    testWidgets('show saves ${picked.name} when picked.', (tester) async {
      await showDialog(tester, current);
      await tester.tap(find.text(title));
      await tester.pump();
      await tester.tap(find.text(t.general.ok));

      verify(() => cubit.update(picked)).called(1);
    });
  }

  // ignore: missing-test-assertion, verify is sufficient.
  testWidgets('show keeps the current theme mode on confirm.', (tester) async {
    await showDialog(tester, .dark);
    await tester.tap(find.text(t.general.ok));

    verify(() => cubit.update(.dark)).called(1);
  });

  // ignore: missing-test-assertion, verify is sufficient.
  testWidgets('show does nothing on cancel.', (tester) async {
    await showDialog(tester, .light);
    await tester.tap(find.text(t.general.cancel));

    verifyNever(() => cubit.update(any()));
  });
}
