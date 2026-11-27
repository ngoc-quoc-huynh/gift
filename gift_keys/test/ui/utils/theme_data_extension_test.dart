import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/static/resources/theme_colors.dart';
import 'package:gift_keys/ui/utils/theme_data_extension.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('customColors', () {
    test('returns correctly.', () {
      const customColors = CustomThemeColors();
      final themeData = ThemeData(extensions: const [customColors]);

      expect(themeData.customColors, customColors);
    });
  });
}
