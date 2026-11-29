import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/resources/custom_theme_colors.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('CustomThemeColors', () {
    test('returns correct default colors.', () {
      const customThemeColors = CustomThemeColors();

      expect(customThemeColors.success, Colors.green);
    });
  });

  group('copyWith', () {
    test(
      'returns correctly if nothing is provided.',
      () => expect(const CustomThemeColors().copyWith().success, Colors.green),
    );

    test(
      'returns correctly if success is provided.',
      () => expect(
        const CustomThemeColors().copyWith(success: Colors.red).success,
        Colors.red,
      ),
    );
  });

  group('lerp', () {
    test('returns same instance if other is null.', () {
      const customThemeColors = CustomThemeColors();

      expect(customThemeColors.lerp(null, 0), same(customThemeColors));
    });

    test(
      'returns original if lerp is 0.',
      () => expect(
        const CustomThemeColors()
            .lerp(
              const CustomThemeColors(success: Colors.red),
              0,
            )
            .success,
        isSameColorAs(Colors.green),
      ),
    );

    test(
      'returns interpolated if lerp is 0.5.',
      () => expect(
        const CustomThemeColors()
            .lerp(
              const CustomThemeColors(success: Colors.red),
              0.5,
            )
            .success,
        isSameColorAs(const Color(0xFFA07943)),
      ),
    );

    test(
      'returns other if lerp is 1.',
      () => expect(
        const CustomThemeColors()
            .lerp(
              const CustomThemeColors(success: Colors.red),
              1,
            )
            .success,
        isSameColorAs(Colors.red),
      ),
    );
  });

  group('harmonized', () {
    test('harmonized modifies success color based on ColorScheme', () {
      const colorScheme = ColorScheme.dark();
      final harmonizedColors = const CustomThemeColors().harmonized(
        colorScheme,
      );

      expect(harmonizedColors.success, isNot(Colors.green));
      expect(
        harmonizedColors.success,
        Colors.green.harmonizeWith(colorScheme.primary),
      );
    });
  });
}
