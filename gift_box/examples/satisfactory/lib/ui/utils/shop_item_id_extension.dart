import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/static/i18n/translations.g.dart';

extension ShopItemIdExtension on ShopItemId {
  String name(Translations t) => _texts(t).name;

  String description(Translations t) => _texts(t).description;

  /// The transcript segment at [index] of Ada's comment on this item.
  String comment(Translations t, int index) => _texts(t).comment[index];

  ({String name, String description, List<String> comment}) _texts(
    Translations t,
  ) {
    final items = t.pages.shopCatalog.items;

    return switch (this) {
      ShopItemId.ada => (
        name: items.ada.name,
        description: items.ada.description,
        comment: items.ada.comment,
      ),
      ShopItemId.coffeeCup => (
        name: items.coffeeCup.name,
        description: items.coffeeCup.description,
        comment: items.coffeeCup.comment,
      ),
      ShopItemId.darkMode => (
        name: items.darkMode.name,
        description: items.darkMode.description,
        comment: items.darkMode.comment,
      ),
      ShopItemId.germanDrive => (
        name: items.germanDrive.name,
        description: items.germanDrive.description,
        comment: items.germanDrive.comment,
      ),
      ShopItemId.reset => (
        name: items.reset.name,
        description: items.reset.description,
        comment: items.reset.comment,
      ),
      ShopItemId.musicTape => (
        name: items.musicTape.name,
        description: items.musicTape.description,
        comment: items.musicTape.comment,
      ),
    };
  }
}
