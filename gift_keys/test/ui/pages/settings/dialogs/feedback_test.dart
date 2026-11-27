import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/repositories/launcher_repository.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/static/config.dart';
import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/feedback.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks.dart';
import '../../../../utils.dart';

void main() {
  final launcherRepository = MockLauncherRepository();

  setUpAll(
    () =>
        Injector.instance
          ..registerSingleton<LauncherRepository>(launcherRepository),
  );

  tearDownAll(Injector.instance.reset);

  // ignore: missing-test-assertion, verify is sufficient.
  testWidgets('show returns correctly.', (tester) async {
    when(
      () => launcherRepository.launchUri(Config.githubDiscussionUri),
    ).thenAnswer((_) => Future<void>.value());

    final widget = TestGoRouter(
      onTestSetup: (context) => WidgetsBinding.instance.addPostFrameCallback(
        (_) => SettingsFeedbackDialog.show(context),
      ),
    );
    await tester.pumpWidget(
      TranslationProvider(child: widget),
    );
    await tester.pump();
    await tester.tap(find.byType(FilledButton).last);

    verify(
      () => launcherRepository.launchUri(Config.githubDiscussionUri),
    ).called(1);
  });
}
