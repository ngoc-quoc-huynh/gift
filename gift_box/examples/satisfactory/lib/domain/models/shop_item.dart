/// The [id] is also the key of saved purchases, so it must not change.
enum ShopItem(final String id, {required final int price}) {
  ada('ada', price: 2),
  darkMode('dark-mode', price: 1),
  germanDrive('german-drive', price: 1),
  coffeeCup('coffee-cup', price: 1),
  reset('reset', price: 3),
  musicTape('music-tape', price: 2);

  /// Whether buying the reset item removes this purchase.
  bool get isResettable => switch (this) {
    .ada || .coffeeCup => false,
    .darkMode || .germanDrive || .reset || .musicTape => true,
  };

  static ShopItem? tryById(String id) =>
      values.where((item) => item.id == id).firstOrNull;
}
