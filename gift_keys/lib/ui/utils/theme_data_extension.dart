import 'package:gift_keys/ui/resources/custom_theme_colors.dart';
import 'package:material_ui/material_ui.dart';

extension ThemeDataExtension on ThemeData {
  CustomThemeColors get customColors =>
      extension<CustomThemeColors>() ??
      (throw StateError('CustomThemeColors not registered'));
}
