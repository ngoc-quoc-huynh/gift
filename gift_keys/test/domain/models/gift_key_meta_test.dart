import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';

void main() {
  group('compareTo', () {
    test('sorts younger birthdays first.', () {
      final older = GiftKeyMeta(id: 1, name: 'A', birthday: DateTime(2024));
      final younger = GiftKeyMeta(id: 2, name: 'B', birthday: DateTime(2025));

      expect([older, younger]..sort(), [younger, older]);
    });

    test('sorts by name on equal birthdays.', () {
      final b = GiftKeyMeta(id: 1, name: 'B', birthday: DateTime(2025));
      final a = GiftKeyMeta(id: 2, name: 'A', birthday: DateTime(2025));

      expect([b, a]..sort(), [a, b]);
    });
  });
}
