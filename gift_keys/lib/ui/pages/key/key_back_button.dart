import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A back button that pops like system back and honors [PopScope].
///
/// The default [BackButton] does nothing on the first route of a nested
/// navigator.
class const KeyBackButton({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BackButton(
      onPressed: () =>
          unawaited(GoRouter.of(context).routerDelegate.popRoute()),
    );
  }
}
