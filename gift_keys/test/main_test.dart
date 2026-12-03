import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/main.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';

void main() {
  testWidgets('StartupErrorApp shows an error.', (tester) async {
    await tester.pumpWidget(
      TranslationProvider(
        child: const StartupErrorApp(),
      ),
    );

    expect(find.text(t.general.error), findsOneWidget);
  });
}
