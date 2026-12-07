import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/blocs/settings/settings_cubit.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/settings/dialogs/settings_feedback_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks.dart';

void main() {
  final settings = MockSettingsCubit();

  setUpAll(() {
    registerFallbackValue(Uri());
    Injector.instance.registerFactory<SettingsCubit>(() => settings);
  });

  tearDownAll(Injector.instance.reset);

  testWidgets('shows an error when the feedback link cannot open.', (
    tester,
  ) async {
    final states = StreamController<SettingsState>();
    addTearDown(states.close);
    whenListen(
      settings,
      states.stream,
      initialState: const SettingsInitial(),
    );
    when(() => settings.openFeedback(any())).thenAnswer(
      (_) async => states.add(const SettingsFeedbackOnFailure()),
    );

    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => SettingsFeedbackDialog.show(context),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
  });
}
