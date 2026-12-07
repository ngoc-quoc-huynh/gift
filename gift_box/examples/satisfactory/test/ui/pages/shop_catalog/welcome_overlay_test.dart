import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/welcome_overlay.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/welcome_overlay_scope.dart';
import 'package:gift_box_satisfactory/ui/resources/config.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final welcome = find.textContaining(Config.name, findRichText: true);

  Future<void> pumpOverlay(WidgetTester tester, Key key) => tester.pumpWidget(
    TranslationProvider(
      child: MaterialApp(
        home: WelcomeOverlayScope(
          child: WelcomeOverlay(key: key, child: const SizedBox()),
        ),
      ),
    ),
  );

  testWidgets('shows the welcome once per scope.', (tester) async {
    await pumpOverlay(tester, const ValueKey(1));
    expect(welcome, findsOneWidget);

    await tester.pumpAndSettle();
    expect(welcome, findsNothing);

    await pumpOverlay(tester, const ValueKey(2));
    expect(welcome, findsNothing);
  });
}
