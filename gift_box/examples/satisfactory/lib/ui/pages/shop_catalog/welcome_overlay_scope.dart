import 'package:material_ui/material_ui.dart';

class const WelcomeOverlayScope({
  required final Widget child,
  super.key,
}) extends StatefulWidget {
  static bool hasShown(BuildContext context) => _of(context)._hasShown;

  static void markShown(BuildContext context) => _of(context)._hasShown = true;

  static _WelcomeOverlayScopeState _of(BuildContext context) =>
      context.findAncestorStateOfType<_WelcomeOverlayScopeState>()!;

  @override
  State<WelcomeOverlayScope> createState() => _WelcomeOverlayScopeState();
}

class _WelcomeOverlayScopeState() extends State<WelcomeOverlayScope> {
  bool _hasShown = false;

  @override
  Widget build(BuildContext context) => widget.child;
}
