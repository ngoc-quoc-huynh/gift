import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:material_ui/material_ui.dart';

typedef CountdownColors = ({Color background, Color foreground});

/// The look that the buttons in front of a photo share.
extension CountdownButtonStyleExtension on CountdownColors {
  ButtonStyle get buttonStyle => FilledButton.styleFrom(
    backgroundColor: background,
    disabledBackgroundColor: background,
    foregroundColor: foreground,
    disabledForegroundColor: foreground,
    side: BorderSide(color: foreground.withValues(alpha: 0.2)),
  );
}

/// Countdown colors derived from a photo or theme color.
extension CountdownColorExtension on Color {
  /// A muted background and matching text color from a dark neutral scheme.
  CountdownColors get mutedCountdownColors {
    // ColorScheme.fromSeed gives the same two colors but computes 49 roles.
    final scheme = SchemeNeutral(
      sourceColorHct: Hct.fromInt(toARGB32()),
      isDark: true,
      contrastLevel: 0,
    );
    return (
      background: Color(scheme.primaryContainer),
      foreground: Color(scheme.onPrimaryContainer),
    );
  }
}
