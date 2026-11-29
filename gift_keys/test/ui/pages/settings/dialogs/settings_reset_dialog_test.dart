import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/blocs/settings/settings_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/settings_reset_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks.dart';
import '../../../../utils.dart';

void main() {
  // ignore: missing-test-assertion, verify is sufficient.
  testWidgets('show returns correctly.', (tester) async {
    final cubit = MockSettingsCubit();
    whenListen(
      cubit,
      const Stream<SettingsState>.empty(),
      initialState: const SettingsInitial(version: '1.0.0'),
    );
    when(cubit.resetKeys).thenAnswer((_) => Future<void>.value());

    final widget = BlocProvider<SettingsCubit>(
      create: (_) => cubit,
      child: TestGoRouter(
        onTestSetup: (context) => WidgetsBinding.instance.addPostFrameCallback(
          (_) => SettingsResetDialog.show(context),
        ),
      ),
    );
    await tester.pumpWidget(
      TranslationProvider(child: widget),
    );
    await tester.pump();
    await tester.tap(find.byType(TextButton).last);

    verify(cubit.resetKeys).called(1);
  });
}
