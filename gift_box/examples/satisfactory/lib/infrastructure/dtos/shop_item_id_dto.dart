import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';

enum ShopItemIdDto {
  ada('ada'),
  darkMode('dark-mode'),
  germanDrive('german-drive'),
  coffeeCup('coffee-cup'),
  reset('reset'),
  musicTape('music-tape');

  const ShopItemIdDto(this.id);

  factory ShopItemIdDto.byId(String id) => switch (id) {
    'ada' => ada,
    'dark-mode' => darkMode,
    'german-drive' => germanDrive,
    'coffee-cup' => coffeeCup,
    'reset' => reset,
    'music-tape' => musicTape,
    String() => throw FormatException('Unknown shop item id.', id),
  };

  final String id;

  ShopItemId toDomain() => switch (this) {
    ShopItemIdDto.ada => ShopItemId.ada,
    ShopItemIdDto.darkMode => ShopItemId.darkMode,
    ShopItemIdDto.germanDrive => ShopItemId.germanDrive,
    ShopItemIdDto.coffeeCup => ShopItemId.coffeeCup,
    ShopItemIdDto.reset => ShopItemId.reset,
    ShopItemIdDto.musicTape => ShopItemId.musicTape,
  };
}
