import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/blocs/settings/settings_cubit.dart';
import 'package:gift_keys/ui/pages/settings/settings_app_version.dart';
import 'package:material_ui/material_ui.dart';

import '../../../mocks.dart';

void main() {
  final cubit = MockSettingsCubit();

  setUp(
    () => whenListen(
      cubit,
      const Stream<SettingsState>.empty(),
      initialState: const SettingsInitial(version: '1.0.0'),
    ),
  );

  // 0: no system bar, 24: gesture navigation, 48: 3-button navigation.
  for (final inset in [0.0, 24.0, 48.0]) {
    testWidgets('shows the full version above a $inset bottom inset.', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(padding: .only(bottom: inset)),
            child: BlocProvider<SettingsCubit>.value(
              value: cubit,
              child: const Scaffold(bottomNavigationBar: SettingsAppVersion()),
            ),
          ),
        ),
      );

      final version = find.text('1.0.0');
      final paragraph = tester.renderObject<RenderParagraph>(version);
      expect(
        paragraph.size.height,
        paragraph.getMaxIntrinsicHeight(.infinity),
      );
      final screenHeight =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(
        tester.getBottomLeft(version).dy,
        lessThanOrEqualTo(screenHeight - inset),
      );
    });
  }
}
