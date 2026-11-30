import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/blocs/settings/settings_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/settings_reset_dialog.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks.dart';
import '../../../../utils.dart';

void main() {
  final cubit = MockSettingsCubit();

  setUp(() {
    whenListen(
      cubit,
      const Stream<SettingsState>.empty(),
      initialState: const SettingsInitial(),
    );
    when(cubit.resetKeys).thenAnswer((_) => Future<void>.value());
  });

  tearDown(() => reset(cubit));

  Future<void> showDialog(WidgetTester tester) async {
    await tester.pumpWidget(
      TranslationProvider(
        child: BlocProvider<SettingsCubit>.value(
          value: cubit,
          child: const TestGoRouter(
            onReady: SettingsResetDialog.show,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  // ignore: missing-test-assertion, verify is sufficient.
  testWidgets('show resets the keys on confirm.', (tester) async {
    await showDialog(tester);
    await tester.tap(find.text(t.general.ok));

    verify(cubit.resetKeys).called(1);
  });

  // ignore: missing-test-assertion, verify is sufficient.
  testWidgets('show does nothing on cancel.', (tester) async {
    await showDialog(tester);
    await tester.tap(find.text(t.general.cancel));

    verifyNever(cubit.resetKeys);
  });
}
