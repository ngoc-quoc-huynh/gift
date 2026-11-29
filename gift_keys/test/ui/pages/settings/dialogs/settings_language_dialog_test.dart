import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_keys/ui/blocs/language_option.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/settings_language_dialog.dart';
import 'package:material_ui/material_ui.dart';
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

  Future<void> showDialog(WidgetTester tester) async {
    await tester.pumpWidget(
      TranslationProvider(
        child: BlocProvider<LanguageOptionHydratedValueCubit>.value(
          value: cubit,
          child: TestGoRouter(
            onTestSetup: (context) =>
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => SettingsLanguageDialog.show(context, .english),
                ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  // ignore: missing-test-assertion, verify is sufficient.
  testWidgets('show saves the picked language on confirm.', (tester) async {
    await showDialog(tester);
    await tester.tap(
      find.text(
        AppLocale.en.translations.pages.settings.dialogs.language.german,
      ),
    );
    await tester.pump();
    await tester.tap(find.byType(TextButton).last);

    verify(() => cubit.update(.german)).called(1);
  });

  // ignore: missing-test-assertion, verify is sufficient.
  testWidgets('show does nothing on cancel.', (tester) async {
    await showDialog(tester);
    await tester.tap(find.byType(TextButton).first);

    verifyNever(() => cubit.update(any()));
  });
}
