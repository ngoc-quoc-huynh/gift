import 'package:gift_box_satisfactory/ui/resources/colors.dart';
import 'package:gift_box_satisfactory/ui/resources/sizes.dart';
import 'package:material_ui/material_ui.dart';

final class const CustomTheme._() {
  static final light = _buildTheme(
    colorScheme: .fromSeed(
      seedColor: CustomColors.orange,
    ),
  );

  static final dark = _buildTheme(
    colorScheme: .fromSeed(
      seedColor: CustomColors.orange,
      brightness: .dark,
    ),
  );

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
  }) => ThemeData(
    appBarTheme: const AppBarTheme(centerTitle: true),
    colorScheme: colorScheme,
    textTheme: _typography.white.apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    ),
    dialogTheme: const DialogThemeData(
      actionsPadding: EdgeInsets.only(
        left: Sizes.horizontalPadding,
        right: Sizes.horizontalPadding,
        bottom: Sizes.verticalPadding / 2,
      ),
      constraints: BoxConstraints(
        minWidth: 280,
        maxWidth: Sizes.maxWidgetWidthConstraint,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(.circular(20)),
      ),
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

  static final _typography = Typography.material2021();
}
