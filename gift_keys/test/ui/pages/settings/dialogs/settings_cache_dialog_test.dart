import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/blocs/settings/settings_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/settings_cache_dialog.dart';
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
      initialState: const SettingsInitial(),
    );
    when(cubit.clearCache).thenAnswer((_) => Future<void>.value());
  });

  tearDown(() {
    imageCache.clear();
    reset(cubit);
  });

  Future<void> showDialog(WidgetTester tester) async {
    await tester.pumpWidget(
      TranslationProvider(
        child: BlocProvider<SettingsCubit>.value(
          value: cubit,
          child: TestGoRouter(
            onTestSetup: (context) => WidgetsBinding.instance
                .addPostFrameCallback((_) => SettingsCacheDialog.show(context)),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  // ignore: missing-test-assertion, verify is sufficient.
  testWidgets('show clears the cache on confirm.', (tester) async {
    await showDialog(tester);
    await tester.tap(find.byType(TextButton).last);

    verify(cubit.clearCache).called(1);
  });

  testWidgets('show leaves the image cache to the page.', (tester) async {
    addPendingImage();
    await showDialog(tester);
    await tester.tap(find.byType(TextButton).last);

    expect(imageCache.pendingImageCount, 1);
  });

  // ignore: missing-test-assertion, verify is sufficient.
  testWidgets('show does nothing on cancel.', (tester) async {
    await showDialog(tester);
    await tester.tap(find.byType(TextButton).first);

    verifyNever(cubit.clearCache);
  });
}
