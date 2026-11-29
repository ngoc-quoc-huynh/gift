import 'package:dynamic_color/dynamic_color.dart';
import 'package:material_ui/material_ui.dart';

class const CustomThemeColors({final Color success = Colors.green})
    extends ThemeExtension<CustomThemeColors> {
  @override
  CustomThemeColors copyWith({Color? success}) =>
      CustomThemeColors(success: success ?? this.success);

  @override
  CustomThemeColors lerp(ThemeExtension<CustomThemeColors>? other, double t) =>
      switch (other) {
        CustomThemeColors() => CustomThemeColors(
          success: Color.lerp(success, other.success, t)!,
        ),
        _ => this,
      };

  CustomThemeColors harmonized(ColorScheme colorScheme) =>
      copyWith(success: success.harmonizeWith(colorScheme.primary));
}
