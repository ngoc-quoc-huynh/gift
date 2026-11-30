import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';

void main() {
  test('toString hides the name and birthday.', () {
    final meta = GiftKeyMeta(id: 1, name: 'Secret', birthday: DateTime(1999));

    expect(meta.toString(), isNot(contains('Secret')));
    expect(meta.toString(), isNot(contains('1999')));
  });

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

    test('ignores case when sorting by name.', () {
      final bob = GiftKeyMeta(id: 1, name: 'Bob', birthday: DateTime(2025));
      final anna = GiftKeyMeta(id: 2, name: 'anna', birthday: DateTime(2025));

      expect([bob, anna]..sort(), [anna, bob]);
    });

    test('sorts by id on equal birthdays and names.', () {
      final second = GiftKeyMeta(id: 2, name: 'A', birthday: DateTime(2025));
      final first = GiftKeyMeta(id: 1, name: 'A', birthday: DateTime(2025));

      expect([second, first]..sort(), [first, second]);
    });
  });
}
