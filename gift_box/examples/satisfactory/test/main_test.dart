import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/main.dart';
import 'package:gift_box_satisfactory/static/i18n/translations.g.dart';

void main() {
  testWidgets('StartupErrorApp shows an error.', (tester) async {
    await tester.pumpWidget(
      TranslationProvider(child: const StartupErrorApp()),
    );

    expect(find.text(t.general.error), findsOneWidget);
  });
}
