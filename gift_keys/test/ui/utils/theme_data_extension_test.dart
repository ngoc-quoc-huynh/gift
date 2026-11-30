import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/resources/theme_colors.dart';
import 'package:gift_keys/ui/utils/theme_data_extension.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('customColors', () {
    test('returns the registered extension.', () {
      const customColors = CustomThemeColors();
      final themeData = ThemeData(extensions: const [customColors]);

      expect(themeData.customColors, same(customColors));
    });

    test('throws StateError when not registered.', () {
      expect(() => ThemeData().customColors, throwsStateError);
    });
  });
}
