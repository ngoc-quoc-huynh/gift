import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/blocs/hydrated_value/cubit.dart';
import 'package:gift_keys/domain/models/language.dart';
import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/language.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks.dart';
import '../../../../utils.dart';

void main() {
  testWidgets('show returns correctly.', (tester) async {
    final cubit = MockLanguageOptionHydratedValueCubit();
    whenListen(
      cubit,
      const Stream<LanguageOption>.empty(),
      initialState: LanguageOption.english,
    );
    when(cubit.close).thenAnswer((_) => Future.value());

    final widget = BlocProvider<LanguageOptionHydratedValueCubit>(
      create: (_) => cubit,
      child: TestGoRouter(
        onTestSetup: (context) => WidgetsBinding.instance.addPostFrameCallback(
          (_) => SettingsLanguageDialog.show(context, LanguageOption.english),
        ),
      ),
    );
    await tester.pumpWidget(
      TranslationProvider(child: widget),
    );
    await tester.pump();
    await tester.tap(find.byType(TextButton).last);

    expect(cubit.state, LanguageOption.english);
    verify(() => cubit.update(LanguageOption.english)).called(1);
  });
}
