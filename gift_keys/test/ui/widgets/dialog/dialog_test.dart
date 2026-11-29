import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/resources/sizes.dart';
import 'package:gift_keys/ui/widgets/dialog/dialog.dart';
import 'package:gift_keys/ui/widgets/dialog/radio_dialog_option.dart';
import 'package:material_ui/material_ui.dart';

import '../../../utils.dart';

void main() {
  group('radio', () {
    testWidgets('returns the selected value.', (tester) async {
      int? result;
      final widget = TestGoRouter(
        onTestSetup: (context) =>
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              result = await showDialog<int>(
                context: context,
                builder: (_) => CustomDialog.radio(
                  title: 'Title',
                  initialValue: 0,
                  options: const [
                    RadioDialogOption(title: 'Option 0', value: 0),
                    RadioDialogOption(title: 'Option 1', value: 1),
                  ],
                ),
              );
            }),
      );

      await tester.pumpWidget(
        TranslationProvider(child: widget),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Option 1'));
      await tester.pump();
      final button = find.byType(TextButton);
      expect(button, findsNWidgets(2));
      await tester.tap(button.last);
      await tester.pumpAndSettle();

      expect(button, findsNothing);
      expect(result, 1);
    });
  });
  for (final (name, dialog) in [
    (
      'alert',
      const CustomDialog.alert(
        title: 'Title',
        content: Text('Content'),
        actions: [.cancel()],
      ),
    ),
    (
      'normal',
      const CustomDialog.normal(
        title: 'Title',
        content: Text('Content'),
        action: SizedBox(),
      ),
    ),
  ]) {
    testWidgets('$name pads its content horizontally.', (tester) async {
      await tester.pumpWidget(
        TranslationProvider(child: MaterialApp(home: dialog)),
      );

      expect(
        find.ancestor(
          of: find.text('Content'),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Padding &&
                widget.padding ==
                    const EdgeInsets.symmetric(
                      horizontal: Sizes.horizontalPadding,
                    ),
          ),
        ),
        findsOneWidget,
      );
    });
  }
}
