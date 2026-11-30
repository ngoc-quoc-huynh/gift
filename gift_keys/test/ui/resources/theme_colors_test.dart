import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/resources/theme_colors.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test(
    'defaults success to green.',
    () => expect(const CustomThemeColors().success, Colors.green),
  );

  group('copyWith', () {
    test(
      'keeps the current color when nothing is provided.',
      () => expect(
        const CustomThemeColors(success: Colors.red).copyWith().success,
        Colors.red,
      ),
    );

    test(
      'replaces the color when success is provided.',
      () => expect(
        const CustomThemeColors().copyWith(success: Colors.red).success,
        Colors.red,
      ),
    );
  });

  group('lerp', () {
    test('returns the same instance when other is null.', () {
      const customThemeColors = CustomThemeColors();

      expect(customThemeColors.lerp(null, 0), same(customThemeColors));
    });

    for (final (fraction, expected) in [
      (0.0, Colors.green),
      (0.5, Color.lerp(Colors.green, Colors.red, 0.5)!),
      (1.0, Colors.red),
    ]) {
      test(
        'interpolates from green to red at $fraction.',
        () => expect(
          const CustomThemeColors()
              .lerp(const CustomThemeColors(success: Colors.red), fraction)
              .success,
          isSameColorAs(expected),
        ),
      );
    }
  });

  group('harmonized', () {
    test('harmonizes success with the primary color.', () {
      const colorScheme = ColorScheme.dark();

      expect(
        const CustomThemeColors().harmonized(colorScheme).success,
        Colors.green.harmonizeWith(colorScheme.primary),
      );
    });
  });
}
