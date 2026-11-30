import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/widgets/dialog/alert_dialog_action.dart';
import 'package:material_ui/material_ui.dart';

import '../../../utils.dart';

void main() {
  Future<Object?> tapAction(
    WidgetTester tester,
    AlertDialogAction action,
  ) async {
    late Future<Object?> result;
    await tester.pumpWidget(
      TranslationProvider(
        child: TestGoRouter(
          onReady: (context) => result = showDialog<Object>(
            context: context,
            builder: (_) => Dialog(child: action),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();

    return await result;
  }

  group('cancel', () {
    testWidgets('closes the dialog without a result.', (tester) async {
      final result = await tapAction(
        tester,
        const AlertDialogAction.cancel(),
      );

      expect(find.byType(Dialog), findsNothing);
      expect(result, isNull);
    });
  });

  group('confirm', () {
    testWidgets('closes the dialog with the result.', (tester) async {
      final result = await tapAction(
        tester,
        AlertDialogAction.confirm(result: () => 'picked'),
      );

      expect(find.byType(Dialog), findsNothing);
      expect(result, 'picked');
    });
  });
}
