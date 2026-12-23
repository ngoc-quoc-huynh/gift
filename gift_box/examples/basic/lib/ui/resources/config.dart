import 'package:gift_box/ui.dart';

final class const Config._() {
  // TODO: Adjust the end of the countdown, e.g. DateTime(2027, 1, 1).
  static final countdownEnd = DateTime.now().add(const Duration(seconds: 10));

  // TODO: Adjust skin color if needed.
  static const skin = Skin.purple;

  // TODO: Adjust AID if needed, this should match the apduservice.xml.
  static const aid = 'F000000001';

  // TODO: Adjust PIN, this should match the gift_keys key.
  static const pin = '1234';
}
