import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_keys/ui/blocs/language_option.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/settings_language_dialog.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks.dart';
import '../../../../utils.dart';

void main() {
  final cubit = MockLanguageOptionHydratedValueCubit();

  setUpAll(() => registerFallbackValue(LanguageOption.system));

  setUp(
    () => whenListen(
      cubit,
      const Stream<LanguageOption>.empty(),
      initialState: LanguageOption.english,
    ),
  );

  tearDown(() => reset(cubit));

  Future<void> showDialog(WidgetTester tester, LanguageOption current) async {
    when(() => cubit.state).thenReturn(current);
    await tester.pumpWidget(
      TranslationProvider(
        child: BlocProvider<LanguageOptionHydratedValueCubit>.value(
          value: cubit,
          child: const TestGoRouter(
            onReady: SettingsLanguageDialog.show,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  final language = t.pages.settings.dialogs.language;
  for (final (title, picked, current) in [
    (language.english, LanguageOption.english, LanguageOption.german),
    (language.german, LanguageOption.german, LanguageOption.english),
    (language.device, LanguageOption.system, LanguageOption.english),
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
  testWidgets('show keeps the current language on confirm.', (tester) async {
    await showDialog(tester, .german);
    await tester.tap(find.text(t.general.ok));

    verify(() => cubit.update(.german)).called(1);
  });

  // ignore: missing-test-assertion, verify is sufficient.
  testWidgets('show does nothing on cancel.', (tester) async {
    await showDialog(tester, .english);
    await tester.tap(find.text(t.general.cancel));

    verifyNever(() => cubit.update(any()));
  });
}
