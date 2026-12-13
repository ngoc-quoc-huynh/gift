/// The [id] is also the key of saved purchases, so it must not change.
enum ShopItemId(final String id) {
  ada('ada'),
  darkMode('dark-mode'),
  germanDrive('german-drive'),
  coffeeCup('coffee-cup'),
  reset('reset'),
  musicTape('music-tape');

  /// Whether buying the reset item removes this purchase.
  bool get isResettable => switch (this) {
    .ada || .coffeeCup => false,
    .darkMode || .germanDrive || .reset || .musicTape => true,
  };

  static ShopItemId? tryById(String id) =>
      values.where((item) => item.id == id).firstOrNull;
}
