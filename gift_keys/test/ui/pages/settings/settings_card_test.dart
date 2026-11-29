import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/pages/settings/settings_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (count, dividers) in [(0, 0), (1, 0), (3, 2)]) {
    testWidgets('shows $dividers dividers between $count children.', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SettingsCard(
            children: [for (var i = 0; i < count; i++) Text('$i')],
          ),
        ),
      );

      expect(find.byType(Text), findsNWidgets(count));
      expect(find.byType(Divider), findsNWidgets(dividers));
    });
  }
}
