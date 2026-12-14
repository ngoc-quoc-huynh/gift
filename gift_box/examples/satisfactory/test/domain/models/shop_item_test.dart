import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';

void main() {
  test('tryById returns the matching item.', () {
    for (final item in ShopItem.values) {
      expect(ShopItem.tryById(item.id), item);
    }
  });

  test(
    'tryById returns null for an unknown id.',
    () => expect(ShopItem.tryById('unknown'), isNull),
  );
}
