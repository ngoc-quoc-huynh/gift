import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/src/ui/utils/countdown_colors.dart';
import 'package:material_ui/material_ui.dart';

import '../../utils.dart';

void main() {
  test('matches both dark neutral ColorScheme.fromSeed roles.', () {
    const seeds = [
      Colors.black,
      Colors.white,
      Colors.red,
      Colors.green,
      Colors.blue,
    ];

    for (final seed in seeds) {
      expect(
        seed.mutedCountdownColors,
        muted(seed),
        reason: 'Seed $seed',
      );
    }
  });
}
