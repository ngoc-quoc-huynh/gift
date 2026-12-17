import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/resources/assets.dart';
import 'package:gift_box_satisfactory/ui/utils/shop_item_extension.dart';

void main() {
  final t = AppLocale.en.buildSync();
  final items = t.pages.shopCatalog.items;

  test('name returns the item name.', () {
    expect(ShopItem.ada.name(t), items.ada.name);
    expect(ShopItem.musicTape.name(t), items.musicTape.name);
  });

  test('description returns the item description.', () {
    expect(ShopItem.darkMode.description(t), items.darkMode.description);
  });

  test('comment returns the transcript segment.', () {
    expect(ShopItem.coffeeCup.comment(t, 2), items.coffeeCup.comment[2]);
  });

  test('image, catalogHeight and detailHeight match the shop catalog.', () {
    expect(ShopItem.ada.image, Assets.ada);
    expect(ShopItem.ada.catalogHeight, 50);
    expect(ShopItem.ada.detailHeight, 100);
    expect(ShopItem.musicTape.catalogHeight, 85);
    expect(ShopItem.coffeeCup.detailHeight, 175);
  });

  test('every Ada audio is a bundled asset.', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final assets = (await AssetManifest.loadFromAssetBundle(
      rootBundle,
    )).listAssets();

    for (final item in ShopItem.values) {
      expect(assets, contains(item.adaAudio.path));
    }
    expect(assets, contains(Assets.unlockAudio));
  });

  test('every Ada audio has one start time per text.', () {
    for (final locale in AppLocale.values) {
      final t = locale.buildSync();

      for (final item in ShopItem.values) {
        final count = item.adaAudio.segmentOffsets.length;

        expect(() => item.comment(t, count - 1), returnsNormally);
        expect(() => item.comment(t, count), throwsRangeError);
      }
    }
  });
}
