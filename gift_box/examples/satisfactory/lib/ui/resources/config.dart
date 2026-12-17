import 'package:gift_box_satisfactory/ui/resources/skin.dart';

final class const Config._() {
  // TODO: Adjust skin color if needed.
  static const skin = Skin.red;

  static const name = 'Quoc';

  // TODO: Adjust birthday if needed.
  static final birthday = DateTime(2025, 10, 22);

  // TODO: Adjust AID if needed, this should match the apduservice.xml.
  static const aid = 'F000000001';

  // TODO: Adjust PIN, this should match the gift_keys key.
  static const pin = '1234';

  static const carouselAnimationDuration = Duration(milliseconds: 500);
  static const carouselImageDuration = Duration(seconds: 5);
}
