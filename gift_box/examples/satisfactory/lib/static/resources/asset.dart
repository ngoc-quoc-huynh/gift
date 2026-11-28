import 'package:path/path.dart';

enum Asset {
  // Awesome shop items
  ada('images/shop/ada.webp'),
  coupon('images/shop/coupon.webp'),
  coffeeCup('images/shop/coffee_cup.webp'),
  darkMode('images/shop/dark_mode.webp'),
  germanDrive('images/shop/german_drive.webp'),
  musicTape('images/shop/music_tape.webp'),
  reset('images/shop/reset.webp'),

  // Rive files
  gift('rive/gift.riv'),
  satisfactory('rive/satisfactory.riv'),

  // Others
  launcherIcon('images/launcher_icon.webp');

  const Asset(this.path);

  final String path;

  static const _assetDir = 'assets';

  String call() => join(_assetDir, path);
}
