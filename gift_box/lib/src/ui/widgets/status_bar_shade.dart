import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the status bar readable on any photo: white icons on a soft shade.
class const StatusBarShade({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Align(
      alignment: .topCenter,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: .light.copyWith(
          // Replaces the hard strip that Flutter draws before Android 15.
          statusBarColor: Colors.transparent,
        ),
        child: Container(
          height: 3 * MediaQuery.paddingOf(context).top,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: .topCenter,
              end: .bottomCenter,
              // The first third lies behind the status bar. With less shade,
              // white would be hard to read there on a bright photo.
              colors: [
                Colors.black54,
                Colors.black54,
                Colors.black26,
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
