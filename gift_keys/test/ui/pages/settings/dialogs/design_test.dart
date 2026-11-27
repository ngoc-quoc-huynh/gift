import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/blocs/hydrated_value/cubit.dart';
import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/design.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks.dart';
import '../../../../utils.dart';

void main() {
  testWidgets('show returns correctly.', (tester) async {
    final cubit = MockThemeModeHydratedValueCubit();
    whenListen(
      cubit,
      const Stream<ThemeMode>.empty(),
      initialState: ThemeMode.light,
    );
    when(cubit.close).thenAnswer((_) => Future.value());

    final widget = BlocProvider<ThemeModeHydratedValueCubit>(
      create: (_) => cubit,
      child: TestGoRouter(
        onTestSetup: (context) => WidgetsBinding.instance.addPostFrameCallback(
          (_) => SettingsDesignDialog.show(context, ThemeMode.light),
        ),
      ),
    );
    await tester.pumpWidget(
      TranslationProvider(child: widget),
    );
    await tester.pump();
    await tester.tap(find.byType(TextButton).last);

    expect(cubit.state, ThemeMode.light);
    verify(() => cubit.update(ThemeMode.light)).called(1);
  });
}
