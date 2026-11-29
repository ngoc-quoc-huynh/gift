import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/use_cases/clear_cache_use_case.dart';
import 'package:gift_keys/domain/use_cases/load_app_version_use_case.dart';
import 'package:gift_keys/domain/use_cases/open_uri_use_case.dart';
import 'package:gift_keys/ui/blocs/settings/settings_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/settings_feedback_dialog.dart';
import 'package:gift_keys/ui/resources/config.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks.dart';
import '../../../../utils.dart';

void main() {
  final imageRepository = MockImageRepository();
  final launcherRepository = MockLauncherRepository();

  // ignore: missing-test-assertion, verify is sufficient.
  testWidgets('show returns correctly.', (tester) async {
    when(
      () => launcherRepository.launchUri(Config.githubDiscussionUri),
    ).thenAnswer((_) => Future<void>.value());

    final appInfoRepository = MockAppInfoRepository();
    when(() => appInfoRepository.version).thenReturn('1.0.0');
    final cubit = SettingsCubit(
      ClearCacheUseCase(imageRepository),
      OpenUriUseCase(launcherRepository),
      MockResetKeysUseCase(),
      LoadAppVersionUseCase(appInfoRepository),
    );
    addTearDown(cubit.close);

    final widget = BlocProvider<SettingsCubit>.value(
      value: cubit,
      child: TestGoRouter(
        onTestSetup: (context) => WidgetsBinding.instance.addPostFrameCallback(
          (_) => SettingsFeedbackDialog.show(context),
        ),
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
