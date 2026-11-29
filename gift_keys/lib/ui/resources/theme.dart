import 'package:dynamic_color/dynamic_color.dart';
import 'package:gift_keys/ui/resources/sizes.dart';
import 'package:gift_keys/ui/resources/theme_colors.dart';
import 'package:material_ui/material_ui.dart';

final class const CustomTheme._() {
  static final ThemeData lightTheme = _themeData(.light);

  static final ThemeData darkTheme = _themeData(.dark);

  static ThemeData _themeData(Brightness brightness) {
    final colorScheme = _colorScheme(brightness);
    return ThemeData(
      colorScheme: colorScheme,
      dialogTheme: const DialogThemeData(
        actionsPadding: .only(
          left: Sizes.horizontalPadding,
          right: Sizes.horizontalPadding,
          bottom: Sizes.verticalPadding / 2,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: .all(.circular(12)),
        ),
      ),
      extensions: [const CustomThemeColors().harmonized(colorScheme)],
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        errorMaxLines: 3,
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: const FadeForwardsPageTransitionsBuilder(),
        },
      ),
      // ignore: deprecated_member_use, since we want to use the updated version.
      progressIndicatorTheme: const ProgressIndicatorThemeData(year2023: false),
    );
  }

  static ColorScheme _colorScheme(Brightness brightness) => .fromSeed(
    brightness: brightness,
    seedColor: Colors.purple,
  ).harmonized();
}
