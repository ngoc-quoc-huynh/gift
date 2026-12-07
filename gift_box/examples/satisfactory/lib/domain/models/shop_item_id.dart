/// The [id] is also the key of saved purchases, so it must not change.
enum ShopItemId(final String id) {
  ada('ada'),
  darkMode('dark-mode'),
  germanDrive('german-drive'),
  coffeeCup('coffee-cup'),
  reset('reset'),
  musicTape('music-tape');

  static ShopItemId? tryById(String id) =>
      values.where((item) => item.id == id).firstOrNull;
}
