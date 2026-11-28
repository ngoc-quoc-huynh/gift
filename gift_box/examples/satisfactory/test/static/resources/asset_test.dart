import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/static/resources/asset.dart';

void main() {
  test(
    'call returns correctly.',
    () {
      expect(Asset.ada(), 'assets/images/shop/ada.webp');
      expect(Asset.coupon(), 'assets/images/shop/coupon.webp');
      expect(Asset.coffeeCup(), 'assets/images/shop/coffee_cup.webp');
      expect(Asset.darkMode(), 'assets/images/shop/dark_mode.webp');
      expect(Asset.germanDrive(), 'assets/images/shop/german_drive.webp');
      expect(Asset.musicTape(), 'assets/images/shop/music_tape.webp');
      expect(Asset.reset(), 'assets/images/shop/reset.webp');
      expect(Asset.gift(), 'assets/rive/gift.riv');
      expect(Asset.satisfactory(), 'assets/rive/satisfactory.riv');
    },
  );
}
