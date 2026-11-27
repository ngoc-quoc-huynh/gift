import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/interfaces/file.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/cache.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks.dart';
import '../../../../utils.dart';

void main() {
  final fileApi = MockFileApi();

  setUpAll(
    () => Injector.instance..registerSingleton<FileApi>(fileApi),
  );

  tearDownAll(Injector.instance.reset);

  // ignore: missing-test-assertion, verify is sufficient.
  testWidgets('show returns correctly.', (tester) async {
    when(fileApi.clearCache).thenAnswer((_) => Future<void>.value());

    final widget = TestGoRouter(
      onTestSetup: (context) => WidgetsBinding.instance.addPostFrameCallback(
        (_) => SettingsCacheDialog.show(context),
      ),
    );
    await tester.pumpWidget(
      TranslationProvider(child: widget),
    );
    await tester.pump();
    await tester.tap(find.byType(TextButton).last);

    verify(fileApi.clearCache).called(1);
  });
}
