import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';

void main() {
  test('tryById returns the matching id.', () {
    for (final id in ShopItemId.values) {
      expect(ShopItemId.tryById(id.id), id);
    }
  });

  test(
    'tryById returns null for an unknown id.',
    () => expect(ShopItemId.tryById('unknown'), isNull),
  );
}
