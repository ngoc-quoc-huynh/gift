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
      await tester.pumpWidget(
        TranslationProvider(
          child: TestGoRouter(
            onReady: (context) async {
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
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Option 1'));
      await tester.pump();
      await tester.tap(find.text(t.general.ok));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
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

      final surface = tester.getRect(
        find
            .ancestor(
              of: find.text('Content'),
              matching: find.byType(Material),
            )
            .first,
      );
      final content = tester.getRect(find.text('Content'));
      expect(content.left - surface.left, Sizes.horizontalPadding);
      expect(surface.right - content.right, Sizes.horizontalPadding);
    });
  }
}
