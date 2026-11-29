import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/blocs/settings/settings_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/settings_feedback_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks.dart';
import '../../../../utils.dart';

void main() {
  final cubit = MockSettingsCubit();

  setUp(() {
    whenListen(
      cubit,
      const Stream<SettingsState>.empty(),
      initialState: const SettingsInitial(version: '1.0.0'),
    );
    when(cubit.openFeedback).thenAnswer((_) => Future<void>.value());
  });

  tearDown(() => reset(cubit));

  Future<void> showDialog(WidgetTester tester) async {
    await tester.pumpWidget(
      TranslationProvider(
        child: BlocProvider<SettingsCubit>.value(
          value: cubit,
          child: TestGoRouter(
            onTestSetup: (context) =>
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => SettingsFeedbackDialog.show(context),
                ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  // ignore: missing-test-assertion, verify is sufficient.
  testWidgets('show opens feedback on confirm.', (tester) async {
    await showDialog(tester);
    await tester.tap(find.byType(FilledButton));

    verify(cubit.openFeedback).called(1);
  });

  // ignore: missing-test-assertion, verify is sufficient.
  testWidgets('show does nothing on close.', (tester) async {
    await showDialog(tester);
    await tester.tap(find.byType(CloseButton));

    verifyNever(cubit.openFeedback);
  });
}
