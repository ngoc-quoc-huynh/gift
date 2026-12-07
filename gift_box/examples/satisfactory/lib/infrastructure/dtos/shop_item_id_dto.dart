import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';

enum ShopItemIdDto(final String id) {
  ada('ada'),
  darkMode('dark-mode'),
  germanDrive('german-drive'),
  coffeeCup('coffee-cup'),
  reset('reset'),
  musicTape('music-tape');

  factory byId(String id) => switch (id) {
    'ada' => ada,
    'dark-mode' => darkMode,
    'german-drive' => germanDrive,
    'coffee-cup' => coffeeCup,
    'reset' => reset,
    'music-tape' => musicTape,
    String() => throw FormatException('Unknown shop item id.', id),
  };

  ShopItemId toDomain() => switch (this) {
    .ada => ShopItemId.ada,
    .darkMode => ShopItemId.darkMode,
    .germanDrive => ShopItemId.germanDrive,
    .coffeeCup => ShopItemId.coffeeCup,
    .reset => ShopItemId.reset,
    .musicTape => ShopItemId.musicTape,
  };
}
