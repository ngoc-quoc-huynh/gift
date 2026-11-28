import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/static/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/utils/shop_item_id_extension.dart';

void main() {
  final t = AppLocale.en.buildSync();
  final items = t.pages.shopCatalog.items;

  test('name returns the item name.', () {
    expect(ShopItemId.ada.name(t), items.ada.name);
    expect(ShopItemId.musicTape.name(t), items.musicTape.name);
  });

  test('description returns the item description.', () {
    expect(ShopItemId.darkMode.description(t), items.darkMode.description);
  });

  test('comment returns the transcript segment.', () {
    expect(ShopItemId.coffeeCup.comment(t, 2), items.coffeeCup.comment[2]);
  });
}
