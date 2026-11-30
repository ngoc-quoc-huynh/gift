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

  tearDown(() => reset(cubit));

  Future<void> showDialog(WidgetTester tester) async {
    await tester.pumpWidget(
      TranslationProvider(
        child: BlocProvider<SettingsCubit>.value(
          value: cubit,
          child: const TestGoRouter(
            onReady: SettingsCacheDialog.show,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  // ignore: missing-test-assertion, verify is sufficient.
  testWidgets('show clears the cache on confirm.', (tester) async {
    await showDialog(tester);
    await tester.tap(find.text(t.general.ok));

    verify(cubit.clearCache).called(1);
  });

  testWidgets('show leaves the image cache to the page.', (tester) async {
    addPendingImage();
    await showDialog(tester);
    await tester.tap(find.text(t.general.ok));

    expect(imageCache.pendingImageCount, 1);
  });

  // ignore: missing-test-assertion, verify is sufficient.
  testWidgets('show does nothing on cancel.', (tester) async {
    await showDialog(tester);
    await tester.tap(find.text(t.general.cancel));

    verifyNever(cubit.clearCache);
  });
}
